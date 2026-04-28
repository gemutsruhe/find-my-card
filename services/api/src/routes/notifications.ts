import type { FastifyInstance } from 'fastify';

import type { CardFinderStore } from '../domain/store.js';

export async function registerNotificationRoutes(
  app: FastifyInstance,
  store: CardFinderStore,
) {
  app.get('/v1/notifications', async () => {
    return store.listAlertNotifications();
  });
}
