import { randomUUID } from 'node:crypto';

import type {
  AlertSubscription,
  AlertSubscriptionInput,
  LostCardReport,
  LostCardReportInput,
} from '../domain/models.js';
import type { CardFinderStore } from '../domain/store.js';

export class InMemoryStore implements CardFinderStore {
  private readonly lostCardReports: LostCardReport[] = [];
  private readonly alertSubscriptions: AlertSubscription[] = [];

  async createLostCardReport(
    input: LostCardReportInput,
  ): Promise<LostCardReport> {
    const report: LostCardReport = {
      id: randomUUID(),
      status: 'reported',
      createdAt: new Date().toISOString(),
      ...input,
    };

    this.lostCardReports.unshift(report);
    return report;
  }

  async listLostCardReports(): Promise<LostCardReport[]> {
    return [...this.lostCardReports];
  }

  async createAlertSubscription(
    input: AlertSubscriptionInput,
  ): Promise<AlertSubscription> {
    const subscription: AlertSubscription = {
      id: randomUUID(),
      createdAt: new Date().toISOString(),
      ...input,
    };

    this.alertSubscriptions.unshift(subscription);
    return subscription;
  }

  async listAlertSubscriptions(): Promise<AlertSubscription[]> {
    return [...this.alertSubscriptions];
  }
}
