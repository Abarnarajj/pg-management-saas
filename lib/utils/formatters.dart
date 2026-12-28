String formatRupees(num amount) {
  final isNegative = amount < 0;
  final value = amount.abs().round().toString();
  if (value.length <= 3) {
    return '${isNegative ? '-' : ''}₹$value';
  }
  final lastThree = value.substring(value.length - 3);
  var remaining = value.substring(0, value.length - 3);
  final parts = <String>[];
  while (remaining.length > 2) {
    parts.insert(0, remaining.substring(remaining.length - 2));
    remaining = remaining.substring(0, remaining.length - 2);
  }
  if (remaining.isNotEmpty) {
    parts.insert(0, remaining);
  }
  return '${isNegative ? '-' : ''}₹${parts.join(',')},$lastThree';
}
