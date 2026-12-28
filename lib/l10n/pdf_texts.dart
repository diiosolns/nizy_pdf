import 'package:pdfrx/pdfrx.dart';

import 'app_localizations.dart';

/// Gives the PDF viewer the app's own words, for screen readers.
class PdfTexts extends PdfrxLocalizations {
  const PdfTexts._(this._l10n);

  final AppLocalizations _l10n;

  static final delegate = PdfrxLocalizations.delegate(
    (locale) => PdfTexts._(lookupAppLocalizations(locale)),
  );

  @override
  String pageLabel(int pageNumber) => _l10n.readerPageShort(pageNumber);
}
