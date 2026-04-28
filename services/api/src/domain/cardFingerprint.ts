import { createHmac } from 'node:crypto';

const developmentSecret = 'development-card-finder-secret';

export function normalizeCardNumber(value: string): string {
  return value.replace(/\D/g, '');
}

export function cardLastFour(cardNumber: string): string {
  const normalized = normalizeCardNumber(cardNumber);
  return normalized.slice(-4);
}

export function createCardFingerprint(cardNumber: string): string {
  const secret = process.env.CARD_FINGERPRINT_SECRET ?? developmentSecret;

  return createHmac('sha256', secret)
    .update(normalizeCardNumber(cardNumber))
    .digest('hex');
}
