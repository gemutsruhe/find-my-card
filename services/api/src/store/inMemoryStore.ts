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
        body: `${report.storageLocationName}에 보관 중입니다.`,
        createdAt: new Date().toISOString(),
      });
    }
  }
}

function matchesRegisteredCard(
  card: RegisteredCard,
  report: LostCardReportInput,
): boolean {
  const registeredName = normalizeName(card.ownerNameEnglish);
  const reportedName = normalizeName(report.ownerNameEnglish);

  return (
    card.cardFingerprint === report.cardFingerprint &&
    registeredName === reportedName
  );
}

function normalizeName(value: string): string {
  return value.replace(/\s/g, '').toLocaleLowerCase();
}
