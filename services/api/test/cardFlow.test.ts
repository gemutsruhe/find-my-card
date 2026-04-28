import { describe, expect, it } from 'vitest';

import { buildApp } from '../src/app.js';

describe('card flow', () => {
  it('registers an owned card and notifies when a finder reports it', async () => {
    const app = await buildApp({ logger: false });

    const cardResponse = await app.inject({
      method: 'POST',
      url: '/v1/cards',
      payload: {
        cardNumber: '1234567812345678',
        ownerName: '홍길동',
        ownerNameEnglish: 'GILDONG HONG',
        deviceToken: 'test-device',
      },
    });
    const card = cardResponse.json() as { id: string; cardLastFour: string };

    expect(cardResponse.statusCode).toBe(201);
    expect(card).toMatchObject({
      cardLastFour: '5678',
      ownerName: '홍길동',
      ownerNameEnglish: 'GILDONG HONG',
    });
    expect(card).not.toHaveProperty('cardNumber');
    expect(card).not.toHaveProperty('cardFingerprint');

    const reportResponse = await app.inject({
      method: 'POST',
      url: '/v1/found-card-reports',
      payload: {
        cardNumber: '1234567812345678',
        ownerName: '홍길동',
        ownerNameEnglish: 'GILDONG HONG',
        storageLocationName: '강남역 유실물센터',
        storageAddress: '서울 강남구 강남대로',
        storageLatitude: 37.4979,
        storageLongitude: 127.0276,
        foundAt: new Date().toISOString(),
      },
    });

    expect(reportResponse.statusCode).toBe(201);
    expect(reportResponse.json()).toMatchObject({
      cardLastFour: '5678',
      ownerName: '홍길동',
      storageLocationName: '강남역 유실물센터',
      status: 'matched',
      matchedCardIds: [card.id],
    });

    const notificationResponse = await app.inject({
      method: 'GET',
      url: '/v1/notifications',
    });

    expect(notificationResponse.statusCode).toBe(200);
    expect(notificationResponse.json()).toHaveLength(1);

    await app.close();
  });
});
