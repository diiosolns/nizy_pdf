import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keeps the store texts within the limits of Google Play and the App Store.
void main() {
  void check(String folder, Map<String, int> limits, {bool bytes = false}) {
    for (final MapEntry(key: name, value: most) in limits.entries) {
      test('$folder/$name.txt', () {
        final text = File('store/$folder/$name.txt')
            .readAsStringSync()
            .trimRight();
        expect(text, isNotEmpty);
        expect(
          bytes ? utf8.encode(text).length : text.length,
          lessThanOrEqualTo(most),
        );
      });
    }
  }

  for (final language in ['en-US', 'sw']) {
    check('google-play/$language', {
      'title': 30,
      'short_description': 80,
      'full_description': 4000,
      'release_notes': 500,
    });
  }
  check('app-store/en-US', {
    'name': 30,
    'subtitle': 30,
    'promotional_text': 170,
    'description': 4000,
  });
  check('app-store/en-US', {'keywords': 100}, bytes: true);
}
