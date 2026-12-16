String formatActivityDay(DateTime date) {
  final local = date.toLocal();
  const months = [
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
  return '${local.day} ${months[local.month - 1]}';
}

String formatMoney(double amount, String currency) {
  final sign = amount < 0 ? '-' : '';
  final abs = amount.abs();
  final whole = abs.floor();
  final cents = ((abs - whole) * 100).round().toString().padLeft(2, '0');
  final grouped = _groupDigits(whole);
  return '$sign$currency $grouped.$cents';
}

String _groupDigits(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}
