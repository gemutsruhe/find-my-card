class AlertSubscriptionDraft {
  const AlertSubscriptionDraft({
    required this.region,
    required this.deviceToken,
    this.issuer,
    this.cardLastFour,
  });

  final String region;
  final String deviceToken;
  final String? issuer;
  final String? cardLastFour;

  Map<String, Object?> toJson() {
    return {
      'region': region,
      'deviceToken': deviceToken,
      if (issuer != null && issuer!.isNotEmpty) 'issuer': issuer,
      if (cardLastFour != null && cardLastFour!.isNotEmpty)
        'cardLastFour': cardLastFour,
    };
  }
}

class AlertSubscription {
  const AlertSubscription({
    required this.id,
    required this.region,
    required this.deviceToken,
    required this.createdAt,
    this.issuer,
    this.cardLastFour,
  });

  final String id;
  final String region;
  final String deviceToken;
  final DateTime createdAt;
  final String? issuer;
  final String? cardLastFour;

  factory AlertSubscription.fromJson(Map<String, Object?> json) {
    return AlertSubscription(
      id: json['id'] as String,
      region: json['region'] as String,
      deviceToken: json['deviceToken'] as String,
      issuer: json['issuer'] as String?,
      cardLastFour: json['cardLastFour'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'region': region,
      'deviceToken': deviceToken,
      'createdAt': createdAt.toUtc().toIso8601String(),
      if (issuer != null && issuer!.isNotEmpty) 'issuer': issuer,
      if (cardLastFour != null && cardLastFour!.isNotEmpty)
        'cardLastFour': cardLastFour,
    };
  }
}
