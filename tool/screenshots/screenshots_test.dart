// Writes design screenshots to docs/design/phase-2. Not part of the test suite.
//
//   flutter test tool/screenshots/screenshots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/features/home/home_view.dart';
import 'package:nizy_pdf/features/tools/tools_view.dart';

import '../../test/support/example_documents.dart';
import '../../test/support/test_app.dart';

const _phone = Size(390, 844);

Future<void> _loadFonts() async {
  // The fonts ship with the Flutter SDK that runs this test.
  final sdk = File(Platform.resolvedExecutable).path.split('/bin/cache/').first;
  final fonts = '$sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await File('$fonts/$name').readAsBytes());
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    roboto.addFont(read('Roboto-$weight.ttf'));
  }
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(read('MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<void> _capture(WidgetTester tester, String name) async {
  final view = tester.binding.renderViews.first;
  await tester.runAsync(() async {
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(view.paintBounds);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('docs/design/phase-2/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
  });
}

void _screen(WidgetTester tester, Size size) {
  setScreen(tester, size);
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
}

void main() {
  setUpAll(_loadFonts);

  for (final dark in [false, true]) {
    final suffix = dark ? 'dark' : 'light';

    testWidgets('app $suffix', (tester) async {
      _screen(tester, _phone);
      resetPreferences({'theme': suffix});
      await tester.pumpWidget(await buildApp());
      await tester.pumpAndSettle();
      await _capture(tester, 'app-home-$suffix');
      for (final label in ['Favourites', 'Tools', 'Settings']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        await _capture(tester, 'app-${label.toLowerCase()}-$suffix');
      }
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      await _capture(tester, 'app-theme-sheet-$suffix');
    });

    HomeView home({bool grid = false}) => HomeView(
      now: exampleNow,
      recent: exampleRecent,
      continueReading: exampleContinue,
      showGrid: grid,
      onOpenPdf: () {},
      onOpen: (_) {},
      onMore: (_) {},
      onFind: (_) {},
      onSearch: () {},
      onSort: () {},
      onToggleGrid: () {},
    );

    testWidgets('example views $suffix', (tester) async {
      _screen(tester, _phone);
      await tester.pumpWidget(wrapView(home(), dark: dark));
      await _capture(tester, 'example-home-$suffix');
      await tester.pumpWidget(wrapView(home(grid: true), dark: dark));
      await _capture(tester, 'example-home-grid-$suffix');
      await tester.pumpWidget(
        wrapView(ToolsView(onSelect: (_) {}), dark: dark),
      );
      await _capture(tester, 'example-tools-$suffix');
      _screen(tester, const Size(1180, 760));
      await tester.pumpWidget(wrapView(home(grid: true), dark: dark));
      await _capture(tester, 'example-tablet-$suffix');
    });
  }
}
