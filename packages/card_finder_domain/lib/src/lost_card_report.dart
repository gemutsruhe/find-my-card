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
    required this.issuer,
    required this.cardLastFour,
    required this.locationDescription,
    required this.contactChannel,
    required this.lostAt,
  });

  final String issuer;
  final String cardLastFour;
  final String locationDescription;
  final String contactChannel;
  final DateTime lostAt;

  Map<String, Object?> toJson() {
    return {
      'issuer': issuer,
      'cardLastFour': cardLastFour,
      'locationDescription': locationDescription,
      'contactChannel': contactChannel,
      'lostAt': lostAt.toUtc().toIso8601String(),
    };
  }
}

class LostCardReport {
  const LostCardReport({
    required this.id,
    required this.issuer,
    required this.cardLastFour,
    required this.locationDescription,
    required this.contactChannel,
    required this.lostAt,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String issuer;
  final String cardLastFour;
  final String locationDescription;
  final String contactChannel;
  final DateTime lostAt;
  final LostCardReportStatus status;
  final DateTime createdAt;

  factory LostCardReport.fromJson(Map<String, Object?> json) {
    return LostCardReport(
      id: json['id'] as String,
      issuer: json['issuer'] as String,
      cardLastFour: json['cardLastFour'] as String,
      locationDescription: json['locationDescription'] as String,
      contactChannel: json['contactChannel'] as String,
      lostAt: DateTime.parse(json['lostAt'] as String),
      status: LostCardReportStatus.parse(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'issuer': issuer,
      'cardLastFour': cardLastFour,
      'locationDescription': locationDescription,
      'contactChannel': contactChannel,
      'lostAt': lostAt.toUtc().toIso8601String(),
      'status': status.value,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }
}
