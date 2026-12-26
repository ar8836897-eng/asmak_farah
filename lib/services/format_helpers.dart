String formatQty(double qty) {
  final isWhole = (qty - qty.roundToDouble()).abs() < 0.005;
  if (isWhole) return qty.round().toString();
  final fixed = qty.toStringAsFixed(2);
  if (!fixed.contains('.')) return fixed;
  final trimmed =
      fixed.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return trimmed.isEmpty ? '0' : trimmed;
}

String formatMoney(double amount, String currencySymbol) {
  final isNegative = amount < 0;
  final absVal = amount.abs();
  final isWhole = (absVal - absVal.roundToDouble()).abs() < 0.005;
  final raw = isWhole ? absVal.round().toString() : absVal.toStringAsFixed(2);
  final parts = raw.split('.');
  final intPart = parts[0].replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]},',
  );
  final decPart = parts.length > 1
      ? parts[1].replaceFirst(RegExp(r'0+$'), '')
      : '';
  final numStr = decPart.isEmpty ? intPart : '$intPart.$decPart';
  final sign = isNegative ? '-' : '';
  return '$sign$numStr $currencySymbol';
}

DateTime startOfDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _two(int v) => v.toString().padLeft(2, '0');

String formatDate(DateTime dt) => '${dt.year}/${_two(dt.month)}/${_two(dt.day)}';

String formatTime(DateTime dt) {
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final period = dt.hour < 12 ? 'ص' : 'م';
  return '$hour12:${_two(dt.minute)} $period';
}

String formatDateTime(DateTime dt) => '${formatDate(dt)} - ${formatTime(dt)}';

double parseArabicNumber(String input) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
  final buf = StringBuffer();
  for (final ch in input.trim().split('')) {
    final aIdx = arabicDigits.indexOf(ch);
    if (aIdx >= 0) {
      buf.write(aIdx);
      continue;
    }
    final pIdx = persianDigits.indexOf(ch);
    if (pIdx >= 0) {
      buf.write(pIdx);
      continue;
    }
    if (ch == '٫' || ch == ',') {
      buf.write('.');
      continue;
    }
    buf.write(ch);
  }
  return double.tryParse(buf.toString()) ?? 0;
}
