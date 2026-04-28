import { buildApp } from './app.js';
import { loadEnvFile } from './config/loadEnvFile.js';
import { readEnv } from './config/env.js';

loadEnvFile();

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
