import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nizy_pdf/core/format/document_format.dart';
import 'package:nizy_pdf/l10n/app_localizations_en.dart';

void main() {
  // The app gets this from its localization delegates.
  setUpAll(() => initializeDateFormatting('en'));

  test('file sizes', () {
    const sizes = {
      0: '0 B',
      999: '999 B',
      1000: '1 KB',
      320000: '320 KB',
      999499: '999 KB',
      999600: '1 MB',
      1400000: '1.4 MB',
      99970000: '100 MB',
      250000000: '250 MB',
      1500000000: '1.5 GB',
    };
    for (final MapEntry(:key, :value) in sizes.entries) {
      expect(formatFileSize(key, 'en'), value);
    }
  });

  test('opened dates count calendar days, not hours', () {
    final l10n = AppLocalizationsEn();
    final now = DateTime(2026, 1, 2, 0, 5);
    String format(DateTime date) => formatOpenedDate(date, now, l10n);
    expect(format(DateTime(2026, 1, 2)), 'Today');
    expect(format(DateTime(2026, 1, 1, 23, 59)), 'Yesterday');
    expect(format(DateTime(2025, 12, 31)), '31 Dec 2025');
    expect(
      formatOpenedDate(DateTime(2026, 12, 22), DateTime(2026, 12, 27), l10n),
      '22 Dec',
    );
  });
}
