import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/app/theme/app_colors.dart';

double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  for (final (name, scheme) in [('light', lightScheme), ('dark', darkScheme)]) {
    group('$name theme contrast', () {
      final surfaces = {
        'background': scheme.surface,
        'card': scheme.surfaceContainer,
      };
      for (final MapEntry(key: surface, value: color) in surfaces.entries) {
        final pairs = {
          'heading': (scheme.onSurface, 4.5),
          'secondary text': (scheme.onSurfaceVariant, 4.5),
          'error text': (scheme.error, 4.5),
          'link': (scheme.onPrimaryContainer, 4.5),
          'PDF accent': (Palette.red, 3.0),
        };
        for (final MapEntry(key: use, value: (ink, minimum)) in pairs.entries) {
          test('$use on $surface', () {
            final ratio = contrast(ink, color);
            printOnFailure('$ratio');
            expect(ratio, greaterThanOrEqualTo(minimum));
          });
        }
      }

      test('selected tab', () {
        expect(
          contrast(scheme.onPrimaryContainer, scheme.primaryContainer),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('done mark', () {
        expect(
          contrast(Palette.greenDeep, Palette.greenLight),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('filled button', () {
        expect(
          contrast(Palette.white, Palette.blue),
          greaterThanOrEqualTo(4.5),
        );
      });
    });
  }
}
