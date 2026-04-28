import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import type { CardFinderStore } from '../domain/store.js';

const alertSubscriptionSchema = z.object({
  region: z.string().trim().min(1),
  deviceToken: z.string().trim().min(1),
  issuer: z.string().trim().min(1).optional(),
  cardLastFour: z.string().regex(/^\d{4}$/).optional(),
});

export async function registerAlertSubscriptionRoutes(
  app: FastifyInstance,
  store: CardFinderStore,
) {
  app.get('/v1/alert-subscriptions', async () => {
    return store.listAlertSubscriptions();
  });

  app.post('/v1/alert-subscriptions', async (request, reply) => {
    const parsed = alertSubscriptionSchema.safeParse(request.body);

    if (!parsed.success) {
      return reply.code(400).send({
        message: 'Invalid alert subscription.',
        issues: parsed.error.flatten(),
      });
    }

    const subscription = await store.createAlertSubscription(parsed.data);
    return reply.code(201).send(subscription);
  });
}
