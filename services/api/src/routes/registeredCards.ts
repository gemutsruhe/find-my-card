import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import {
  cardLastFour,
  createCardFingerprint,
  normalizeCardNumber,
} from '../domain/cardFingerprint.js';
import type { RegisteredCard } from '../domain/models.js';
import type { CardFinderStore } from '../domain/store.js';

const optionalTrimmedString = z.preprocess(
  (value) =>
    typeof value === 'string' && value.trim().length === 0 ? undefined : value,
  z.string().trim().min(1).optional(),
);

const registeredCardSchema = z.object({
  cardNumber: z
    .string()
    .transform(normalizeCardNumber)
    .refine((value) => /^\d{16}$/.test(value), {
      message: 'cardNumber must contain 16 digits.',
    }),
  ownerName: optionalTrimmedString,
  ownerNameEnglish: optionalTrimmedString,
  deviceToken: z.string().trim().min(1),
  cardNickname: optionalTrimmedString,
  cardIssuer: optionalTrimmedString,
});

const registeredCardParamsSchema = z.object({
  cardId: z.string().uuid(),
});

export async function registerRegisteredCardRoutes(
  app: FastifyInstance,
  store: CardFinderStore,
) {
  app.get('/v1/cards', async () => {
    const cards = await store.listRegisteredCards();
    return cards.map(toRegisteredCardResponse);
  });

  app.post('/v1/cards', async (request, reply) => {
    const parsed = registeredCardSchema.safeParse(request.body);

    if (!parsed.success) {
      return reply.code(400).send({
        message: 'Invalid card registration.',
        issues: parsed.error.flatten(),
      });
    }

    const card = await store.createRegisteredCard({
      cardFingerprint: createCardFingerprint(parsed.data.cardNumber),
      cardLastFour: cardLastFour(parsed.data.cardNumber),
      ownerName: parsed.data.ownerName,
      ownerNameEnglish: parsed.data.ownerNameEnglish,
      deviceToken: parsed.data.deviceToken,
      cardNickname: parsed.data.cardNickname,
      cardIssuer: parsed.data.cardIssuer,
    });

    return reply.code(201).send(toRegisteredCardResponse(card));
  });

  app.delete('/v1/cards/:cardId', async (request, reply) => {
    const parsed = registeredCardParamsSchema.safeParse(request.params);

    if (!parsed.success) {
      return reply.code(400).send({
        message: 'Invalid card id.',
        issues: parsed.error.flatten(),
      });
    }

    const deleted = await store.deleteRegisteredCard(parsed.data.cardId);
    if (!deleted) {
      return reply.code(404).send({
        message: 'Registered card not found.',
      });
    }

    return reply.code(204).send();
  });
}

function toRegisteredCardResponse(card: RegisteredCard) {
  return {
    id: card.id,
    ownerName: card.ownerName,
    ownerNameEnglish: card.ownerNameEnglish,
    cardLastFour: card.cardLastFour,
    cardNickname: card.cardNickname,
    cardIssuer: card.cardIssuer,
    createdAt: card.createdAt,
  };
}
