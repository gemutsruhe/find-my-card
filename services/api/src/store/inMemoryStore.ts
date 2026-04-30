import { randomUUID } from 'node:crypto';

import type {
  AlertNotification,
  LostCardReport,
  LostCardReportInput,
  RegisteredCard,
  RegisteredCardInput,
} from '../domain/models.js';
import type { CardFinderStore } from '../domain/store.js';

export class InMemoryStore implements CardFinderStore {
  private readonly registeredCards: RegisteredCard[] = [];
  private readonly lostCardReports: LostCardReport[] = [];
  private readonly alertNotifications: AlertNotification[] = [];

  async createRegisteredCard(
    input: RegisteredCardInput,
  ): Promise<RegisteredCard> {
    const card: RegisteredCard = {
      id: randomUUID(),
      createdAt: new Date().toISOString(),
      ...input,
    };

    this.registeredCards.unshift(card);
    return card;
  }

  async listRegisteredCards(): Promise<RegisteredCard[]> {
    return [...this.registeredCards];
  }

  async deleteRegisteredCard(cardId: string): Promise<boolean> {
    const cardIndex = this.registeredCards.findIndex(
      (card) => card.id === cardId,
    );

    if (cardIndex === -1) {
      return false;
    }

    this.registeredCards.splice(cardIndex, 1);

    for (const report of this.lostCardReports) {
      if (!report.matchedCardIds.includes(cardId)) {
        continue;
      }

      report.matchedCardIds = report.matchedCardIds.filter(
        (matchedCardId) => matchedCardId !== cardId,
      );
      if (report.status === 'matched' && report.matchedCardIds.length === 0) {
        report.status = 'reported';
      }
    }

    for (let index = this.alertNotifications.length - 1; index >= 0; index--) {
      if (this.alertNotifications[index]?.cardId === cardId) {
        this.alertNotifications.splice(index, 1);
      }
    }

    return true;
  }

  async createLostCardReport(
    input: LostCardReportInput,
  ): Promise<LostCardReport> {
    const matchedCards = this.registeredCards.filter((card) =>
      matchesRegisteredCard(card, input),
    );
    const report: LostCardReport = {
      id: randomUUID(),
      status: matchedCards.length > 0 ? 'matched' : 'reported',
      matchedCardIds: matchedCards.map((card) => card.id),
      createdAt: new Date().toISOString(),
      ...input,
    };

    this.lostCardReports.unshift(report);
    this.createMatchingNotifications(report, matchedCards);
    return report;
  }

  async listLostCardReports(): Promise<LostCardReport[]> {
    return [...this.lostCardReports];
  }

  async listAlertNotifications(): Promise<AlertNotification[]> {
    return [...this.alertNotifications];
  }

  private createMatchingNotifications(
    report: LostCardReport,
    matchedCards: RegisteredCard[],
  ): void {
    for (const card of matchedCards) {
      this.alertNotifications.unshift({
        id: randomUUID(),
        cardId: card.id,
        reportId: report.id,
        title: '등록한 카드가 습득 신고되었습니다.',
        body: notificationBody(report),
        createdAt: new Date().toISOString(),
      });
    }
  }
}

function matchesRegisteredCard(
  card: RegisteredCard,
  report: LostCardReportInput,
): boolean {
  if (card.cardFingerprint !== report.cardFingerprint) {
    return false;
  }

  const registeredName = normalizeName(card.ownerNameEnglish);
  const reportedName = normalizeName(report.ownerNameEnglish);

  if (registeredName.length === 0 || reportedName.length === 0) {
    return true;
  }

  return registeredName === reportedName;
}

function normalizeName(value?: string): string {
  return value?.replace(/\s/g, '').toLocaleLowerCase() ?? '';
}

function notificationBody(report: LostCardReport): string {
  const cardIssuer = report.cardIssuer?.trim();

  if (cardIssuer == null || cardIssuer.length === 0) {
    return `${report.storageLocationName}에 보관 중입니다.`;
  }

  return `${report.storageLocationName}에 보관 중입니다. 카드사: ${cardIssuer}`;
}
