const creditCardIssuerNames = [
  '롯데카드',
  '비씨카드',
  '삼성카드',
  '신한카드',
  '우리카드',
  '하나카드',
  '현대카드',
  'KB국민카드',
  'NH농협카드',
];

const _creditCardIssuerAliases = <String, List<String>>{
  '비씨카드': ['BC카드', 'BC', '비씨'],
  'KB국민카드': ['국민카드', '국민', 'KB'],
  'NH농협카드': ['농협카드', '농협', 'NH'],
};

Iterable<String> filterCreditCardIssuers(String query, {int? limit}) {
  final normalizedQuery = _normalizeIssuerQuery(query);
  final matches = normalizedQuery.isEmpty
      ? creditCardIssuerNames
      : creditCardIssuerNames.where(
          (issuer) => _matchesCreditCardIssuer(issuer, normalizedQuery),
        );

  return limit == null ? matches : matches.take(limit);
}

bool _matchesCreditCardIssuer(String issuer, String normalizedQuery) {
  final values = [
    issuer,
    ...?_creditCardIssuerAliases[issuer],
  ];

  return values.any((value) {
    final normalizedValue = _normalizeIssuerQuery(value);

    return normalizedValue.contains(normalizedQuery) ||
        _hangulInitials(normalizedValue).contains(normalizedQuery) ||
        _matchesHangulProgressivePrefix(normalizedValue, normalizedQuery);
  });
}

String _normalizeIssuerQuery(String value) {
  return value.replaceAll(RegExp(r'\s+'), '').toLowerCase();
}

bool _matchesHangulProgressivePrefix(String value, String query) {
  final valueRunes = value.runes.toList(growable: false);
  final queryRunes = query.runes.toList(growable: false);

  if (queryRunes.isEmpty || queryRunes.length > valueRunes.length) {
    return false;
  }

  for (var start = 0; start <= valueRunes.length - queryRunes.length; start++) {
    if (_matchesHangulProgressiveAt(valueRunes, queryRunes, start)) {
      return true;
    }
  }

  return false;
}

bool _matchesHangulProgressiveAt(
  List<int> valueRunes,
  List<int> queryRunes,
  int start,
) {
  for (var index = 0; index < queryRunes.length; index++) {
    final valueRune = valueRunes[start + index];
    final queryRune = queryRunes[index];

    if (valueRune == queryRune) {
      continue;
    }

    if (_isCompatibilityConsonant(queryRune) &&
        _hangulInitial(valueRune) == queryRune) {
      continue;
    }

    if (_matchesHangulSyllablePrefix(valueRune, queryRune)) {
      continue;
    }

    return false;
  }

  return true;
}

String _hangulInitials(String value) {
  return String.fromCharCodes(
    value.runes.map((rune) => _hangulInitial(rune) ?? rune),
  );
}

int? _hangulInitial(int rune) {
  const initials = [
    0x3131,
    0x3132,
    0x3134,
    0x3137,
    0x3138,
    0x3139,
    0x3141,
    0x3142,
    0x3143,
    0x3145,
    0x3146,
    0x3147,
    0x3148,
    0x3149,
    0x314a,
    0x314b,
    0x314c,
    0x314d,
    0x314e,
  ];

  final parts = _decomposeHangulSyllable(rune);
  if (parts == null) {
    return null;
  }

  return initials[parts.initialIndex];
}

bool _isCompatibilityConsonant(int rune) {
  return rune >= 0x3131 && rune <= 0x314e;
}

bool _matchesHangulSyllablePrefix(int valueRune, int queryRune) {
  final valueParts = _decomposeHangulSyllable(valueRune);
  final queryParts = _decomposeHangulSyllable(queryRune);

  if (valueParts == null || queryParts == null) {
    return false;
  }

  return valueParts.initialIndex == queryParts.initialIndex &&
      valueParts.medialIndex == queryParts.medialIndex &&
      (queryParts.finalIndex == 0 ||
          valueParts.finalIndex == queryParts.finalIndex);
}

_HangulSyllable? _decomposeHangulSyllable(int rune) {
  const hangulBase = 0xac00;
  const hangulEnd = 0xd7a3;
  const medialCount = 21;
  const finalCount = 28;

  if (rune < hangulBase || rune > hangulEnd) {
    return null;
  }

  final syllableIndex = rune - hangulBase;
  return _HangulSyllable(
    initialIndex: syllableIndex ~/ (medialCount * finalCount),
    medialIndex: (syllableIndex % (medialCount * finalCount)) ~/ finalCount,
    finalIndex: syllableIndex % finalCount,
  );
}

class _HangulSyllable {
  const _HangulSyllable({
    required this.initialIndex,
    required this.medialIndex,
    required this.finalIndex,
  });

  final int initialIndex;
  final int medialIndex;
  final int finalIndex;
}
