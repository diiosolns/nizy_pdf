import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/settings/settings_repository.dart';
import 'package:nizy_pdf/features/settings/privacy_screen.dart';
import 'package:nizy_pdf/l10n/app_localizations.dart';

Map<String, Object?> _read(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, Object?>;

Map<String, String> _texts(Map<String, Object?> file) => {
  for (final MapEntry(:key, :value) in file.entries)
    if (!key.startsWith('@')) key: value! as String,
};

void main() {
  final template = _read('en');
  final english = _texts(template);
  final kiswahili = _texts(_read('sw'));

  /// The values, such as `{name}`, that a text uses.
  Set<String> values(String key, String text) => {
    if (template['@$key'] case {'placeholders': final Map<String, Object?> all})
      for (final name in all.keys)
        if (RegExp('\\{$name[,}]').hasMatch(text)) name,
  };

  test('every text exists in both languages, with the same values', () {
    expect(kiswahili.keys.toSet(), english.keys.toSet());
    for (final MapEntry(:key, :value) in english.entries) {
      expect(kiswahili[key], isNotEmpty, reason: key);
      expect(values(key, kiswahili[key]!), values(key, value), reason: key);
    }
  });

  test('nothing was left in English', () {
    // Names, and signs that need no translation.
    const same = {
      'appName',
      'imagesSizeA4',
      'imagesSizeLetter',
      'rotateDegrees',
      'namePages',
    };
    expect({
      for (final MapEntry(:key, :value) in english.entries)
        if (kiswahili[key] == value) key,
    }, same);
  });

  test('every language can be chosen', () {
    expect(
      {for (final locale in AppLocalizations.supportedLocales) '$locale'},
      {
        for (final language in LanguagePreference.values)
          if (language != LanguagePreference.system) language.name,
      },
    );
  });

  test('docs/PRIVACY_POLICY.md says the same as the app', () {
    final document = File('docs/PRIVACY_POLICY.md').readAsStringSync();
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(Locale(locale.languageCode));
      expect(document, contains(l10n.privacyChanged));
      for (final part in privacyPolicy(l10n)) {
        expect(document, contains('### ${part.title}\n\n${part.body}\n'));
      }
    }
  });
}
