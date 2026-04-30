export type LostCardReportStatus = 'reported' | 'matched' | 'resolved';

export interface RegisteredCardInput {
  cardFingerprint: string;
  cardLastFour: string;
  deviceToken: string;
  ownerName?: string;
  ownerNameEnglish?: string;
  cardNickname?: string;
  cardIssuer?: string;
}

export interface RegisteredCard extends RegisteredCardInput {
  id: string;
  createdAt: string;
}

export interface LostCardReportInput {
  cardFingerprint: string;
  cardLastFour: string;
  ownerName?: string;
  ownerNameEnglish?: string;
  cardIssuer?: string;
  storageLocationName: string;
  foundAt: string;
  storageAddress?: string;
  storageLatitude?: number;
  storageLongitude?: number;
  storageNote?: string;
  reporterContactChannel?: string;
}

export interface LostCardReport extends LostCardReportInput {
  id: string;
  status: LostCardReportStatus;
  matchedCardIds: string[];
  createdAt: string;
}

export interface AlertNotification {
  id: string;
  cardId: string;
  reportId: string;
  title: string;
  body: string;
  createdAt: string;
}
