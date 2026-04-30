import 'validators.dart';

enum LostCardReportStatus {
  reported,
  matched,
  resolved;

  String get value {
    return switch (this) {
      LostCardReportStatus.reported => 'reported',
      LostCardReportStatus.matched => 'matched',
      LostCardReportStatus.resolved => 'resolved',
    };
  }

  static LostCardReportStatus parse(String value) {
    return switch (value) {
      'reported' => LostCardReportStatus.reported,
      'matched' => LostCardReportStatus.matched,
      'resolved' => LostCardReportStatus.resolved,
      _ => LostCardReportStatus.reported,
    };
  }
}

class LostCardReportDraft {
  const LostCardReportDraft({
    required this.cardNumber,
    required this.storageLocationName,
    required this.foundAt,
    this.ownerName,
    this.ownerNameEnglish,
    this.cardIssuer,
    this.storageAddress,
    this.storageLatitude,
    this.storageLongitude,
    this.storageNote,
    this.reporterContactChannel,
  });

  final String cardNumber;
  final String storageLocationName;
  final DateTime foundAt;
  final String? ownerName;
  final String? ownerNameEnglish;
  final String? cardIssuer;
  final String? storageAddress;
  final double? storageLatitude;
  final double? storageLongitude;
  final String? storageNote;
  final String? reporterContactChannel;

  Map<String, Object?> toJson() {
    return {
      'cardNumber': normalizeCardNumber(cardNumber),
      'storageLocationName': storageLocationName,
      'foundAt': foundAt.toUtc().toIso8601String(),
      if (ownerName != null && ownerName!.trim().isNotEmpty)
        'ownerName': ownerName!.trim(),
      if (ownerNameEnglish != null && ownerNameEnglish!.trim().isNotEmpty)
        'ownerNameEnglish': ownerNameEnglish!.trim(),
      if (cardIssuer != null && cardIssuer!.trim().isNotEmpty)
        'cardIssuer': cardIssuer!.trim(),
      if (storageAddress != null && storageAddress!.isNotEmpty)
        'storageAddress': storageAddress,
      if (storageLatitude != null) 'storageLatitude': storageLatitude,
      if (storageLongitude != null) 'storageLongitude': storageLongitude,
      if (storageNote != null && storageNote!.isNotEmpty)
        'storageNote': storageNote,
      if (reporterContactChannel != null && reporterContactChannel!.isNotEmpty)
        'reporterContactChannel': reporterContactChannel,
    };
  }
}

class LostCardReport {
  const LostCardReport({
    required this.id,
    required this.cardLastFour,
    required this.storageLocationName,
    required this.foundAt,
    required this.status,
    required this.createdAt,
    required this.matchedCardIds,
    this.ownerName,
    this.ownerNameEnglish,
    this.cardIssuer,
    this.storageAddress,
    this.storageLatitude,
    this.storageLongitude,
    this.storageNote,
    this.reporterContactChannel,
  });

  final String id;
  final String cardLastFour;
  final String storageLocationName;
  final DateTime foundAt;
  final LostCardReportStatus status;
  final DateTime createdAt;
  final List<String> matchedCardIds;
  final String? ownerName;
  final String? ownerNameEnglish;
  final String? cardIssuer;
  final String? storageAddress;
  final double? storageLatitude;
  final double? storageLongitude;
  final String? storageNote;
  final String? reporterContactChannel;

  factory LostCardReport.fromJson(Map<String, Object?> json) {
    return LostCardReport(
      id: json['id'] as String,
      cardLastFour: json['cardLastFour'] as String,
      storageLocationName: json['storageLocationName'] as String,
      foundAt: DateTime.parse(json['foundAt'] as String),
      status: LostCardReportStatus.parse(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      matchedCardIds: (json['matchedCardIds'] as List<dynamic>? ?? const [])
          .cast<String>(),
      ownerName: json['ownerName'] as String?,
      ownerNameEnglish: json['ownerNameEnglish'] as String?,
      cardIssuer: json['cardIssuer'] as String?,
      storageAddress: json['storageAddress'] as String?,
      storageLatitude: (json['storageLatitude'] as num?)?.toDouble(),
      storageLongitude: (json['storageLongitude'] as num?)?.toDouble(),
      storageNote: json['storageNote'] as String?,
      reporterContactChannel: json['reporterContactChannel'] as String?,
    );
  }
}
