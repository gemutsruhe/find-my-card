bool isValidCardLastFour(String value) {
  return RegExp(r'^\d{4}$').hasMatch(value);
}

String normalizeCardNumber(String value) {
  return value.replaceAll(RegExp(r'\D'), '');
}

bool isValidCardNumber(String value) {
  return RegExp(r'^\d{16}$').hasMatch(normalizeCardNumber(value));
}

String maskCardLastFour(String value) {
  return '**** $value';
}
