import 'validators.dart';

class RegisteredCardDraft {
  const RegisteredCardDraft({
    required this.cardNumber,
    required this.ownerName,
    required this.ownerNameEnglish,
    required this.deviceToken,
  });

  final String cardNumber;
  final String ownerName;
  final String ownerNameEnglish;
  final String deviceToken;

  Map<String, Object?> toJson() {
    return {
      'cardNumber': normalizeCardNumber(cardNumber),
      'ownerName': ownerName,
      'ownerNameEnglish': ownerNameEnglish,
      'deviceToken': deviceToken,
    };
  }
}

class RegisteredCard {
  const RegisteredCard({
    required this.id,
    required this.ownerName,
    required this.ownerNameEnglish,
    required this.cardLastFour,
    required this.createdAt,
  });

  final String id;
  final String ownerName;
  final String ownerNameEnglish;
  final String cardLastFour;
  final DateTime createdAt;

  factory RegisteredCard.fromJson(Map<String, Object?> json) {
    return RegisteredCard(
      id: json['id'] as String,
      ownerName: json['ownerName'] as String,
      ownerNameEnglish: json['ownerNameEnglish'] as String,
      cardLastFour: json['cardLastFour'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
