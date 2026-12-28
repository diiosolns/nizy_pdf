// Writes design screenshots to docs/design/phase-6. Not part of the test suite.
//
//   python3 tool/screenshots/example_files.py
//   flutter test tool/screenshots/screenshots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/data/pdf/pdf_engine.dart';

import '../../test/support/library.dart';
import '../../test/support/test_app.dart';

const _phone = Size(390, 844);
const _down = Offset(0, 900);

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
    final file = File('docs/design/phase-6/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
  });
}

void _screen(WidgetTester tester, Size size) {
  setScreen(tester, size);
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
}

/// Example files for the pictures. The names are made up.
Future<TestLibrary> _exampleLibrary() async {
  final library = TestLibrary();
  final examples = Directory('build/screenshot-files');
  for (final (name, page) in [
    ('Katiba ya kikundi.pdf', null),
    ('Mwongozo wa mtumiaji.pdf', null),
    ('Tenancy agreement.pdf', null),
    ('Business plan 2027.pdf', 4),
    ('School fees 2027.pdf', null),
    ('Safari photos.pdf', null),
  ]) {
    final uri = 'content://files/$name';
    final file = library.addFile(uri, canRename: true).file;
    File('${examples.path}/$name').copySync(file.path);
    final id = await library.documents.resolve(uri);
    library.now = library.now.add(const Duration(seconds: 1));
    final pdf = await PdfEngine().open(
      await library.documents.open(id),
      askPassword: () async => null,
    );
    await library.documents.markOpened(
      id,
      pageCount: pdf.pageCount,
      locked: false,
      sizeBytes: pdf.sizeBytes,
    );
    final thumbnail = await PdfEngine().thumbnail(pdf);
    await library.documents.saveThumbnail(id, thumbnail!);
    await pdf.close();
    if (page != null) await library.documents.savePage(id, page);
  }
  return library;
}

/// The picker gives the app its own copies, which the app deletes.
Future<List<String>> _examplePictures() async {
  final folder = await Directory.systemTemp.createTemp('nizy');
  addTearDown(() => folder.delete(recursive: true));
  return [
    for (var n = 1; n <= 3; n++)
      (await File('build/screenshot-files/photo-$n.jpg')
              .copy('${folder.path}/$n.jpg'))
          .path,
  ];
}

void main() {
  setUpAll(_loadFonts);

  for (final dark in [false, true]) {
    final suffix = dark ? 'dark' : 'light';

    testWidgets('app $suffix', (tester) async {
      _screen(tester, _phone);
      resetPreferences({'theme': suffix});
      Future<void> shot(String name) async {
        await settle(tester);
        // Pictures decode outside the test clock.
        for (final image in find.byType(Image).evaluate()) {
          await tester.runAsync(
            () => precacheImage((image.widget as Image).image, image),
          );
        }
        await settle(tester);
        await _capture(tester, '$name-$suffix');
      }

      final pictures = await tester.runAsync(_examplePictures);
      await tester.runAsync(() async {
        final library = await _exampleLibrary();
        await tester.pumpWidget(
          await buildApp(library: library, pictures: pictures!),
        );
      });
      await settle(tester);
      Future<void> tap(Finder finder) async {
        if (finder.evaluate().isNotEmpty) await tester.ensureVisible(finder);
        await tester.pump();
        await tester.tap(finder);
        await settle(tester, rounds: 30);
      }

      Future<void> back() => tap(find.byType(BackButton).last);
      Future<void> start(String tool, String file) async {
        await tap(find.text(tool));
        await tap(find.text(file).last);
      }

      await tap(find.text('Tools').last);
      await tap(find.text('Merge'));
      await tap(find.text('Business plan 2027.pdf').last);
      await tap(find.text('Tenancy agreement.pdf').last);
      await shot('choose');
      await tap(find.text('Add 2 files'));
      await shot('merge');
      await tester.tap(find.text('Merge 2 files'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await _capture(tester, 'working-$suffix');
      await settle(tester, rounds: 40);
      await shot('result');
      await back();
      await start('Split', 'Business plan 2027.pdf');
      await tester.enterText(find.byType(TextField), '1-4, 5-9');
      await shot('split');
      await back();
      await start('Rotate', 'Business plan 2027.pdf');
      await tap(find.text('2'));
      await tap(find.text('3'));
      await tester.drag(find.byType(CustomScrollView).last, _down);
      await shot('rotate');
      await back();
      await start('Remove pages', 'Business plan 2027.pdf');
      await tap(find.text('2'));
      await tester.drag(find.byType(CustomScrollView).last, _down);
      await shot('remove');
      await back();
      await tap(find.text('Images to PDF'));
      await shot('images');
      await back();
      await start('Compress', 'Safari photos.pdf');
      await shot('compress');
      await tap(find.widgetWithText(FilledButton, 'Compress'));
      for (var i = 0; i < 400 && find.text('Before').evaluate().isEmpty; i++) {
        await settle(tester, rounds: 1);
      }
      await shot('compressed');
      await back();
      await shot('tools');
      await tester.scrollUntilVisible(
        find.text('Files you made'),
        200,
        scrollable: find.byType(Scrollable).hitTestable().last,
      );
      await tap(find.text('Files you made'));
      await shot('files');
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
    });
  }
}
