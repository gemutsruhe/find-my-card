import 'validators.dart';

class RegisteredCardDraft {
  const RegisteredCardDraft({
    required this.cardNumber,
    required this.deviceToken,
    this.ownerName,
    this.ownerNameEnglish,
    this.cardNickname,
    this.cardIssuer,
  });

  final String cardNumber;
  final String deviceToken;
  final String? ownerName;
  final String? ownerNameEnglish;
  final String? cardNickname;
  final String? cardIssuer;

  Map<String, Object?> toJson() {
    return {
      'cardNumber': normalizeCardNumber(cardNumber),
      'deviceToken': deviceToken,
      if (ownerName != null && ownerName!.trim().isNotEmpty)
        'ownerName': ownerName!.trim(),
      if (ownerNameEnglish != null && ownerNameEnglish!.trim().isNotEmpty)
        'ownerNameEnglish': ownerNameEnglish!.trim(),
      if (cardNickname != null && cardNickname!.trim().isNotEmpty)
        'cardNickname': cardNickname!.trim(),
      if (cardIssuer != null && cardIssuer!.trim().isNotEmpty)
        'cardIssuer': cardIssuer!.trim(),
    };
  }
}

class RegisteredCard {
  const RegisteredCard({
    required this.id,
    required this.cardLastFour,
    required this.createdAt,
    this.ownerName,
    this.ownerNameEnglish,
    this.cardNickname,
    this.cardIssuer,
  });

  final String id;
  final String cardLastFour;
  final DateTime createdAt;
  final String? ownerName;
  final String? ownerNameEnglish;
  final String? cardNickname;
  final String? cardIssuer;

  factory RegisteredCard.fromJson(Map<String, Object?> json) {
    return RegisteredCard(
      id: json['id'] as String,
      cardLastFour: json['cardLastFour'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      ownerName: json['ownerName'] as String?,
      ownerNameEnglish: json['ownerNameEnglish'] as String?,
      cardNickname: json['cardNickname'] as String?,
      cardIssuer: json['cardIssuer'] as String?,
    );
  }
}
