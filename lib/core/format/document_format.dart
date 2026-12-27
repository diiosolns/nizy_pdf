import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

/// Decimal units (1 KB = 1000 B), as Android and iOS show file sizes.
String formatFileSize(int bytes, String locale) {
  const units = ['B', 'KB', 'MB', 'GB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (unit < units.length - 1 && value >= (unit == 0 ? 1000 : 999.5)) {
    value /= 1000;
    unit++;
  }
  final pattern = unit >= 2 && value < 99.95 ? '0.#' : '0';
  return '${NumberFormat(pattern, locale).format(value)} ${units[unit]}';
}

/// Today, Yesterday, `22 Dec`, or `22 Dec 2025` for another year.
String formatOpenedDate(DateTime date, DateTime now, AppLocalizations l10n) {
  // UTC days are always 24 hours, so daylight saving cannot shift the count.
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
  if (days == 0) return l10n.dateToday;
  if (days == 1) return l10n.dateYesterday;
  final pattern = date.year == now.year ? 'd MMM' : 'd MMM y';
  return DateFormat(pattern, l10n.localeName).format(date);
}
