bool isValidCardLastFour(String value) {
  return RegExp(r'^\d{4}$').hasMatch(value);
}
