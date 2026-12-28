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

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatDate(DateTime dt) {
  return '${dt.day.toString().padLeft(2, '0')} ${_months[dt.month - 1]} ${dt.year}';
}

String currentYearMonth([DateTime? dt]) {
  final now = dt ?? DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}';
}
