export interface Env {
  host: string;
  port: number;
}

export function readEnv(source: NodeJS.ProcessEnv = process.env): Env {
  const port = Number(source.PORT ?? 4000);

  if (!Number.isInteger(port) || port <= 0) {
    throw new Error('PORT must be a positive integer.');
  }

  return {
    host: source.HOST ?? '0.0.0.0',
    port,
  };
}
