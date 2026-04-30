import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import {
  cardLastFour,
  createCardFingerprint,
  normalizeCardNumber,
} from '../domain/cardFingerprint.js';
import type { LostCardReport } from '../domain/models.js';
import type { CardFinderStore } from '../domain/store.js';

const optionalTrimmedString = z.preprocess(
  (value) =>
    typeof value === 'string' && value.trim().length === 0 ? undefined : value,
  z.string().trim().min(1).optional(),
);

const foundCardReportSchema = z.object({
  cardNumber: z
    .string()
    .transform(normalizeCardNumber)
    .refine((value) => /^\d{16}$/.test(value), {
      message: 'cardNumber must contain 16 digits.',
    }),
  ownerName: optionalTrimmedString,
  ownerNameEnglish: optionalTrimmedString,
  cardIssuer: optionalTrimmedString,
  storageLocationName: z.string().trim().min(1),
  storageAddress: optionalTrimmedString,
  storageLatitude: z.number().min(-90).max(90).optional(),
  storageLongitude: z.number().min(-180).max(180).optional(),
  storageNote: optionalTrimmedString,
  reporterContactChannel: optionalTrimmedString,
  foundAt: z.string().datetime(),
});

export async function registerLostCardRoutes(
  app: FastifyInstance,
  store: CardFinderStore,
) {
  app.get('/v1/found-card-reports', async () => {
    const reports = await store.listLostCardReports();
    return reports.map(toFoundCardReportResponse);
  });

  app.get('/v1/lost-cards', async () => {
    const reports = await store.listLostCardReports();
    return reports.map(toFoundCardReportResponse);
  });

  app.post('/v1/found-card-reports', async (request, reply) => {
    const parsed = foundCardReportSchema.safeParse(request.body);

    if (!parsed.success) {
      return reply.code(400).send({
        message: 'Invalid found card report.',
        issues: parsed.error.flatten(),
      });
    }

    const report = await store.createLostCardReport({
      cardFingerprint: createCardFingerprint(parsed.data.cardNumber),
      cardLastFour: cardLastFour(parsed.data.cardNumber),
      ownerName: parsed.data.ownerName,
      ownerNameEnglish: parsed.data.ownerNameEnglish,
      cardIssuer: parsed.data.cardIssuer,
      storageLocationName: parsed.data.storageLocationName,
      storageAddress: parsed.data.storageAddress,
      storageLatitude: parsed.data.storageLatitude,
      storageLongitude: parsed.data.storageLongitude,
      storageNote: parsed.data.storageNote,
      reporterContactChannel: parsed.data.reporterContactChannel,
      foundAt: parsed.data.foundAt,
    });

    return reply.code(201).send(toFoundCardReportResponse(report));
  });
}

function toFoundCardReportResponse(report: LostCardReport) {
  return {
    id: report.id,
    ownerName: report.ownerName,
    ownerNameEnglish: report.ownerNameEnglish,
    cardLastFour: report.cardLastFour,
    cardIssuer: report.cardIssuer,
    storageLocationName: report.storageLocationName,
    storageAddress: report.storageAddress,
    storageLatitude: report.storageLatitude,
    storageLongitude: report.storageLongitude,
    storageNote: report.storageNote,
    reporterContactChannel: report.reporterContactChannel,
    foundAt: report.foundAt,
    status: report.status,
    matchedCardIds: report.matchedCardIds,
    createdAt: report.createdAt,
  };
}
