import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

const reverseGeocodeQuerySchema = z.object({
  latitude: z.coerce.number().min(-90).max(90),
  longitude: z.coerce.number().min(-180).max(180),
});

const defaultNaverReverseGeocodeUrls = [
  'https://maps.apigw.ntruss.com/map-reversegeocode/v2/gc',
  'https://naveropenapi.apigw.ntruss.com/map-reversegeocode/v2/gc',
];

export async function registerMapRoutes(app: FastifyInstance) {
  app.get('/v1/maps/reverse-geocode', async (request, reply) => {
    const parsed = reverseGeocodeQuerySchema.safeParse(request.query);

    if (!parsed.success) {
      return reply.code(400).send({
        message: 'Invalid coordinates.',
        issues: parsed.error.flatten(),
      });
    }

    const clientId = process.env.NAVER_MAP_CLIENT_ID?.trim();
    const clientSecret = process.env.NAVER_MAP_CLIENT_SECRET?.trim();

    if (!clientId || !clientSecret) {
      return reply.code(503).send({
        message: '네이버 지도 주소 변환 설정이 서버에 없습니다.',
      });
    }

    const urls = reverseGeocodeUrls();
    let lastFailure: ReverseGeocodeFailure | undefined;

    for (const baseUrl of urls) {
      const result = await requestReverseGeocode({
        baseUrl,
        clientId,
        clientSecret,
        latitude: parsed.data.latitude,
        longitude: parsed.data.longitude,
      });

      if (result.ok) {
        const address = parseReverseGeocodeResponse(result.body);
        if (address == null) {
          return reply.code(404).send({
            message: '선택한 위치의 주소를 찾을 수 없습니다.',
          });
        }

        return address;
      }

      lastFailure = result;
      request.log.warn(
        {
          endpoint: baseUrl,
          statusCode: result.statusCode,
          upstreamCode: result.upstreamCode,
          upstreamMessage: result.upstreamMessage,
        },
        'Naver reverse geocoding failed.',
      );
    }

    if (lastFailure != null) {
      return reply.code(502).send({
        message: reverseGeocodeFailureMessage(lastFailure),
        upstreamStatusCode: lastFailure.statusCode,
        upstreamCode: lastFailure.upstreamCode,
      });
    }

    return reply.code(502).send({
      message: '주소를 변환할 수 없습니다. 잠시 후 다시 시도해 주세요.',
    });
  });
}

interface ReverseGeocodeRequest {
  baseUrl: string;
  clientId: string;
  clientSecret: string;
  latitude: number;
  longitude: number;
}

type ReverseGeocodeRequestResult =
  | {
      ok: true;
      body: unknown;
    }
  | ReverseGeocodeFailure;

interface ReverseGeocodeFailure {
  ok: false;
  statusCode?: number;
  upstreamCode?: string;
  upstreamMessage?: string;
}

async function requestReverseGeocode(
  request: ReverseGeocodeRequest,
): Promise<ReverseGeocodeRequestResult> {
  const url = new URL(request.baseUrl);
  url.searchParams.set('request', 'coordsToaddr');
  url.searchParams.set('coords', `${request.longitude},${request.latitude}`);
  url.searchParams.set('sourcecrs', 'epsg:4326');
  url.searchParams.set('orders', 'roadaddr,addr,admcode,legalcode');
  url.searchParams.set('output', 'json');

  const abortController = new AbortController();
  const timeout = setTimeout(() => abortController.abort(), 5000);

  try {
    const response = await fetch(url, {
      headers: {
        'x-ncp-apigw-api-key-id': request.clientId,
        'x-ncp-apigw-api-key': request.clientSecret,
        accept: 'application/json',
      },
      signal: abortController.signal,
    });
    const body = await readJsonBody(response);

    if (!response.ok) {
      const error = parseNaverError(body);
      return {
        ok: false,
        statusCode: response.status,
        upstreamCode: error.code,
        upstreamMessage: error.message,
      };
    }

    return {
      ok: true,
      body,
    };
  } catch (error) {
    return {
      ok: false,
      upstreamMessage:
        error instanceof Error ? error.message : 'Unknown upstream error',
    };
  } finally {
    clearTimeout(timeout);
  }
}

async function readJsonBody(response: Response): Promise<unknown> {
  try {
    return await response.json();
  } catch {
    return null;
  }
}

function reverseGeocodeUrls() {
  const configuredUrl = process.env.NAVER_REVERSE_GEOCODE_URL?.trim();
  return configuredUrl == null || configuredUrl.length === 0
    ? defaultNaverReverseGeocodeUrls
    : [configuredUrl];
}

function reverseGeocodeFailureMessage(failure: ReverseGeocodeFailure) {
  const suffix = [failure.upstreamCode, failure.upstreamMessage]
    .filter((part): part is string => part != null && part.length > 0)
    .join(': ');

  return suffix.length === 0
    ? '주소를 변환할 수 없습니다. 네이버 지도 API 설정을 확인해 주세요.'
    : `주소를 변환할 수 없습니다. 네이버 응답: ${suffix}`;
}

interface ReverseGeocodeResult {
  address: string;
  roadAddress?: string;
  jibunAddress?: string;
}

function parseReverseGeocodeResponse(body: unknown): ReverseGeocodeResult | null {
  const root = asRecord(body);
  const results = root?.results;

  if (!Array.isArray(results)) {
    return null;
  }

  let roadAddress: string | undefined;
  let jibunAddress: string | undefined;
  let fallbackAddress: string | undefined;

  for (const item of results) {
    const result = asRecord(item);
    const name = asString(result?.name);
    const address = formatAddress(result);

    if (address == null) {
      continue;
    }

    fallbackAddress ??= address;
    if (name === 'roadaddr') {
      roadAddress = address;
    } else if (name === 'addr') {
      jibunAddress = address;
    }
  }

  const address = roadAddress ?? jibunAddress ?? fallbackAddress;
  if (address == null) {
    return null;
  }

  return {
    address,
    roadAddress,
    jibunAddress,
  };
}

function parseNaverError(body: unknown) {
  const root = asRecord(body);
  const error = asRecord(root?.error);
  return {
    code:
      asString(error?.errorCode) ??
      asString(error?.code) ??
      asString(root?.errorCode) ??
      asString(root?.code),
    message:
      asString(error?.message) ??
      asString(root?.message) ??
      asString(root?.errorMessage),
  };
}

function formatAddress(result: Record<string, unknown> | null): string | null {
  if (result == null) {
    return null;
  }

  const parts = [
    ...formatRegion(asRecord(result.region)),
    ...formatLand(asRecord(result.land)),
  ].filter((part) => part.length > 0);

  if (parts.length === 0) {
    return null;
  }

  return parts.join(' ');
}

function formatRegion(region: Record<string, unknown> | null): string[] {
  if (region == null) {
    return [];
  }

  return ['area1', 'area2', 'area3', 'area4']
    .map((key) => asString(asRecord(region[key])?.name))
    .filter((name): name is string => name != null && name.length > 0);
}

function formatLand(land: Record<string, unknown> | null): string[] {
  if (land == null) {
    return [];
  }

  const name = asString(land.name);
  const number1 = asString(land.number1);
  const number2 = asString(land.number2);
  const number =
    number1 == null || number1.length === 0
      ? undefined
      : number2 == null || number2.length === 0
        ? number1
        : `${number1}-${number2}`;

  return [name, number].filter(
    (part): part is string => part != null && part.length > 0,
  );
}

function asRecord(value: unknown): Record<string, unknown> | null {
  if (value == null || typeof value !== 'object' || Array.isArray(value)) {
    return null;
  }

  return value as Record<string, unknown>;
}

function asString(value: unknown): string | undefined {
  return typeof value === 'string' ? value.trim() : undefined;
}
