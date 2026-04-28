import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import {
  cardLastFour,
  createCardFingerprint,
  normalizeCardNumber,
} from '../domain/cardFingerprint.js';
import type { RegisteredCard } from '../domain/models.js';
import type { CardFinderStore } from '../domain/store.js';

const registeredCardSchema = z.object({
  cardNumber: z
    .string()
    .transform(normalizeCardNumber)
    .refine((value) => /^\d{16}$/.test(value), {
      message: 'cardNumber must contain 16 digits.',
    }),
  ownerName: z.string().trim().min(1),
  ownerNameEnglish: z.string().trim().min(1),
  deviceToken: z.string().trim().min(1),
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
    });

    return reply.code(201).send(toRegisteredCardResponse(card));
  });
}

function toRegisteredCardResponse(card: RegisteredCard) {
  return {
    id: card.id,
    ownerName: card.ownerName,
    ownerNameEnglish: card.ownerNameEnglish,
    cardLastFour: card.cardLastFour,
    createdAt: card.createdAt,
  };
}
