import type {
  AlertNotification,
  LostCardReport,
  LostCardReportInput,
  RegisteredCard,
  RegisteredCardInput,
} from './models.js';

export interface CardFinderStore {
  createRegisteredCard(input: RegisteredCardInput): Promise<RegisteredCard>;
  listRegisteredCards(): Promise<RegisteredCard[]>;
  deleteRegisteredCard(cardId: string): Promise<boolean>;
  createLostCardReport(input: LostCardReportInput): Promise<LostCardReport>;
  listLostCardReports(): Promise<LostCardReport[]>;
  listAlertNotifications(): Promise<AlertNotification[]>;
}
