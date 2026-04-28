class AlertNotification {
  const AlertNotification({
    required this.id,
    required this.cardId,
    required this.reportId,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String cardId;
  final String reportId;
  final String title;
  final String body;
  final DateTime createdAt;

  factory AlertNotification.fromJson(Map<String, Object?> json) {
    return AlertNotification(
      id: json['id'] as String,
      cardId: json['cardId'] as String,
      reportId: json['reportId'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
