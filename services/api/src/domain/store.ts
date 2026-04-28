import type {
  AlertSubscription,
  AlertSubscriptionInput,
  LostCardReport,
  LostCardReportInput,
} from './models.js';

export interface CardFinderStore {
  createLostCardReport(input: LostCardReportInput): Promise<LostCardReport>;
  listLostCardReports(): Promise<LostCardReport[]>;
  createAlertSubscription(
    input: AlertSubscriptionInput,
  ): Promise<AlertSubscription>;
  listAlertSubscriptions(): Promise<AlertSubscription[]>;
}
