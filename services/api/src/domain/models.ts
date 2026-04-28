export type LostCardReportStatus = 'reported' | 'matched' | 'resolved';

export interface LostCardReportInput {
  issuer: string;
  cardLastFour: string;
  locationDescription: string;
  contactChannel: string;
  lostAt: string;
}

export interface LostCardReport extends LostCardReportInput {
  id: string;
  status: LostCardReportStatus;
  createdAt: string;
}

export interface AlertSubscriptionInput {
  region: string;
  deviceToken: string;
  issuer?: string;
  cardLastFour?: string;
}

export interface AlertSubscription extends AlertSubscriptionInput {
  id: string;
  createdAt: string;
}
