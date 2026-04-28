import { buildApp } from './app.js';
import { readEnv } from './config/env.js';

const env = readEnv();
const app = await buildApp();

try {
  await app.listen({
    host: env.host,
    port: env.port,
  });
} catch (error) {
  app.log.error(error);
  process.exit(1);
}
