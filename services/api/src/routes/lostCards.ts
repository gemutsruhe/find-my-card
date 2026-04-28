import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import type { CardFinderStore } from '../domain/store.js';

const lostCardReportSchema = z.object({
  issuer: z.string().trim().min(1),
  cardLastFour: z.string().regex(/^\d{4}$/),
  locationDescription: z.string().trim().min(1),
  contactChannel: z.string().trim().min(1),
  lostAt: z.string().datetime(),
});

export async function registerLostCardRoutes(
  app: FastifyInstance,
  store: CardFinderStore,
) {
  app.get('/v1/lost-cards', async () => {
    return store.listLostCardReports();
  });

  app.post('/v1/lost-cards', async (request, reply) => {
    const parsed = lostCardReportSchema.safeParse(request.body);

    if (!parsed.success) {
      return reply.code(400).send({
        message: 'Invalid lost card report.',
        issues: parsed.error.flatten(),
      });
    }

    const report = await store.createLostCardReport(parsed.data);
    return reply.code(201).send(report);
  });
}
