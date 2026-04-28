import cors from '@fastify/cors';
import Fastify, { type FastifyInstance } from 'fastify';

import type { CardFinderStore } from './domain/store.js';
import { registerHealthRoutes } from './routes/health.js';
import { registerLostCardRoutes } from './routes/lostCards.js';
import { registerMapRoutes } from './routes/maps.js';
import { registerNotificationRoutes } from './routes/notifications.js';
import { registerRegisteredCardRoutes } from './routes/registeredCards.js';
import { InMemoryStore } from './store/inMemoryStore.js';

interface BuildAppOptions {
  logger?: boolean;
  store?: CardFinderStore;
}

export async function buildApp(
  options: BuildAppOptions = {},
): Promise<FastifyInstance> {
  const app = Fastify({
    logger: options.logger ?? true,
  });
  const store = options.store ?? new InMemoryStore();

  app.setErrorHandler((error, _request, reply) => {
    app.log.error(error);
    reply.code(500).send({ message: 'Internal server error.' });
  });

  await app.register(cors, {
    origin: true,
  });
  await registerHealthRoutes(app);
  await registerMapRoutes(app);
  await registerRegisteredCardRoutes(app, store);
  await registerLostCardRoutes(app, store);
  await registerNotificationRoutes(app, store);

  return app;
}
