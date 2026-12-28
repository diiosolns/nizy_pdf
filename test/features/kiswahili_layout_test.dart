import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/l10n/app_localizations.dart';

import '../support/library.dart';
import '../support/test_app.dart';

/// Kiswahili words are often longer than the English ones. A layout overflow
/// fails these tests by itself.
void main() {
  final l10n = lookupAppLocalizations(const Locale('sw'));
  const uri = 'content://files/Ripoti.pdf';

  for (final (size, scale) in const [
    (Size(320, 568), 2.0),
    (Size(320, 568), 1.0),
    (Size(844, 390), 2.0),
  ]) {
    Future<void> start(WidgetTester tester, {bool reader = false}) async {
      resetPreferences({'language': 'sw'});
      setScreen(tester, size, textScale: scale);
      await tester.runAsync(() async {
        final library = TestLibrary();
        handbook.copySync(library.addFile(uri, canRename: true).file.path);
        await library.openLikeReader(uri);
        final picture = File('${library.folder.path}/a.png')
          ..writeAsBytesSync(img.encodePng(img.Image(width: 40, height: 30)));
        await tester.pumpWidget(
          await buildApp(
            library: library,
            incoming: reader ? uri : null,
            pictures: [picture.path],
          ),
        );
      });
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await settle(tester, rounds: 40);
    }

    Future<void> tap(
      WidgetTester tester,
      Finder finder, {
      int rounds = 20,
    }) async {
      await reveal(tester, finder);
      await tester.pump();
      await tester.tap(finder);
      await settle(tester, rounds: rounds);
    }

    Future<void> close(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await settle(tester);
    }

    testWidgets('lists and tools fit, $size, $scale', (tester) async {
      await start(tester);
      await tap(tester, find.byTooltip(l10n.sort));
      await close(tester);
      await tap(tester, find.byTooltip(l10n.showAsGrid));
      await tap(tester, find.byTooltip(l10n.moreOptionsFor('Ripoti.pdf')));
      await tap(tester, find.text(l10n.fileInformation));
      await close(tester);
      await tap(tester, find.byIcon(Icons.star_outline_rounded).last);
      await tap(tester, find.byIcon(Icons.build_outlined));
      for (final tool in [
        l10n.toolMerge,
        l10n.toolSplit,
        l10n.toolExtract,
        l10n.toolRotate,
        l10n.toolRemove,
        l10n.toolCompress,
      ]) {
        await tap(tester, find.text(tool));
        await tap(tester, find.text('Ripoti.pdf').last);
        if (tool == l10n.toolMerge) {
          await tap(tester, find.text(l10n.chooseAdd(1)));
        }
        expect(tester.takeException(), isNull, reason: tool);
        await tap(tester, find.byType(BackButton).last);
      }
      await tap(tester, find.text(l10n.toolImages));
      await tap(tester, find.text(l10n.imagesRun(1)), rounds: 60);
      expect(find.text(l10n.resultSaved), findsOneWidget);
      await tap(tester, find.byType(BackButton).last);
      await tap(tester, find.text(l10n.outputs));
      expect(find.text('Picha.pdf'), findsOneWidget);
    });

    testWidgets('the reader fits, $size, $scale', (tester) async {
      await start(tester, reader: true);
      for (final button in [l10n.readerPages, l10n.readerView]) {
        await tap(tester, find.text(button));
        expect(tester.takeException(), isNull);
        await close(tester);
      }
      await tap(tester, find.byTooltip(l10n.readerMore));
      await close(tester);
      await tap(tester, find.text(l10n.search));
      await tester.enterText(find.byType(TextField), 'harvest');
      await settle(tester, rounds: 30);
      expect(find.textContaining(' kati ya '), findsWidgets);
    });
  }
}
