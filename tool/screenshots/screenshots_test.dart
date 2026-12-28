// Writes design screenshots to docs/design/phase-5. Not part of the test suite.
//
//   python3 tool/screenshots/example_files.py
//   flutter test tool/screenshots/screenshots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/data/documents/bookmark_repository.dart';
import 'package:nizy_pdf/data/pdf/pdf_engine.dart';

import '../../test/support/library.dart';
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
    final file = File('docs/design/phase-5/$name.png');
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
  final documents = await library.list();
  int idOf(String name) =>
      documents.firstWhere((document) => document.name == name).id;
  for (final name in [
    'Katiba ya kikundi.pdf',
    'Business plan 2027.pdf',
    'School fees 2027.pdf',
  ]) {
    await library.documents.setFavourite(idOf(name), true);
  }
  final plan = idOf('Business plan 2027.pdf');
  final bookmarks = BookmarkRepository(library.database);
  for (final (page, name) in [(2, 'Rent and stock'), (7, null), (9, 'Staff')]) {
    await bookmarks.toggle(plan, page);
    if (name == null) continue;
    final marks = await bookmarks.watch(plan).first;
    await bookmarks.rename(
      marks.firstWhere((mark) => mark.page == page).id,
      name,
    );
  }
  return library;
}

void main() {
  setUpAll(_loadFonts);

  for (final dark in [false, true]) {
    final suffix = dark ? 'dark' : 'light';

    testWidgets('app $suffix', (tester) async {
      _screen(tester, _phone);
      resetPreferences({'theme': suffix});
      Future<void> shot(String name) async {
        // Pictures decode outside the test clock.
        for (final image in find.byType(Image).evaluate()) {
          await tester.runAsync(
            () => precacheImage((image.widget as Image).image, image),
          );
        }
        await settle(tester);
        await _capture(tester, '$name-$suffix');
      }

      await tester.runAsync(() async {
        final library = await _exampleLibrary();
        await tester.pumpWidget(await buildApp(library: library));
      });
      await settle(tester);
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await settle(tester, rounds: 20);
      }

      await tap(find.byTooltip('Show as grid'));
      await shot('grid');
      await tap(find.byTooltip('Show as list'));
      await tap(find.text('Favourites'));
      await shot('favourites');
      await tap(find.byTooltip('More options for Business plan 2027.pdf'));
      await shot('menu');
      await tester.tapAt(const Offset(200, 20));
      await settle(tester);
      await tap(find.text('Business plan 2027.pdf').hitTestable());
      await settle(tester, rounds: 40);
      await tap(find.text('Bookmark'));
      await shot('reader');
      await tap(find.text('Pages'));
      await tap(find.text('Bookmarks'));
      await shot('bookmarks');
      await tap(find.byTooltip('More options for Page 7'));
      await tap(find.text('Add name'));
      await tester.enterText(find.byType(TextField).last, 'Suppliers');
      await shot('name');
      await tap(find.text('Save'));
      await tester.tapAt(const Offset(200, 20));
      await settle(tester);
      await tap(find.text('Pages'));
      await tap(find.text('Bookmarks'));
      await tap(find.text('Staff'));
      await tap(find.text('Bookmark'));
      await shot('undo');
      _screen(tester, _phone.flipped);
      await settle(tester, rounds: 30);
      await shot('landscape');
      await tester.pumpWidget(const SizedBox());
    });
  }
}
