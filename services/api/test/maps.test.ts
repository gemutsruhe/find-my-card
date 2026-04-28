import { afterEach, describe, expect, it, vi } from 'vitest';

import { buildApp } from '../src/app.js';

describe('map routes', () => {
  afterEach(() => {
    vi.unstubAllGlobals();
    delete process.env.NAVER_MAP_CLIENT_ID;
    delete process.env.NAVER_MAP_CLIENT_SECRET;
  });

  it('converts coordinates to a road address through Naver', async () => {
    process.env.NAVER_MAP_CLIENT_ID = 'test-client-id';
    process.env.NAVER_MAP_CLIENT_SECRET = 'test-client-secret';
    const fetchMock = vi.fn(async () => {
      return new Response(
        JSON.stringify({
          results: [
            {
              name: 'roadaddr',
              region: {
                area1: { name: '서울특별시' },
                area2: { name: '중구' },
                area3: { name: '태평로1가' },
                area4: { name: '' },
              },
              land: {
                name: '세종대로',
                number1: '110',
                number2: '',
              },
            },
          ],
        }),
        { status: 200 },
      );
    });
    vi.stubGlobal('fetch', fetchMock);
    const app = await buildApp({ logger: false });

    const response = await app.inject({
      method: 'GET',
      url: '/v1/maps/reverse-geocode?latitude=37.5666&longitude=126.9784',
    });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toMatchObject({
      address: '서울특별시 중구 태평로1가 세종대로 110',
      roadAddress: '서울특별시 중구 태평로1가 세종대로 110',
    });
    expect(fetchMock).toHaveBeenCalledOnce();
    expect(fetchMock.mock.calls[0]?.[0].toString()).toContain(
      'coords=126.9784%2C37.5666',
    );

    await app.close();
  });

  it('requires Naver reverse geocoding credentials', async () => {
    const app = await buildApp({ logger: false });

    const response = await app.inject({
      method: 'GET',
      url: '/v1/maps/reverse-geocode?latitude=37.5666&longitude=126.9784',
    });

    expect(response.statusCode).toBe(503);
    expect(response.json()).toMatchObject({
      message: '네이버 지도 주소 변환 설정이 서버에 없습니다.',
    });

    await app.close();
  });
});
