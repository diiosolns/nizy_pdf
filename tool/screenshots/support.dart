import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/data/pdf/pdf_engine.dart';

import '../../test/support/library.dart';
import '../../test/support/test_app.dart';

Future<void> loadFonts() async {
  // The fonts ship with the Flutter SDK that runs this test.
  final sdk = File(Platform.resolvedExecutable).path.split('/bin/cache/').first;
  final fonts = '$sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await File('$fonts/$name').readAsBytes());
  // Apple's own fonts may not be copied, so its names get Roboto as well.
  for (final family in [
    'Roboto',
    'CupertinoSystemDisplay',
    'CupertinoSystemText',
  ]) {
    final loader = FontLoader(family);
    for (final weight in ['Regular', 'Medium', 'Bold']) {
      loader.addFont(read('Roboto-$weight.ttf'));
    }
    await loader.load();
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(read('MaterialIcons-Regular.otf'));
  await icons.load();
}

/// Writes what is on the screen, once its pictures are there.
Future<void> capture(WidgetTester tester, String path) async {
  await settle(tester);
  // Pictures decode outside the test clock.
  for (final image in find.byType(Image).evaluate()) {
    await tester.runAsync(
      () => precacheImage((image.widget as Image).image, image),
    );
  }
  await settle(tester);
  final view = tester.binding.renderViews.first;
  await tester.runAsync(() async {
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(view.paintBounds);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
  });
}

/// A screen of [pixels] in total.
void setPixels(WidgetTester tester, Size pixels, double ratio) {
  setScreen(tester, pixels);
  tester.view.devicePixelRatio = ratio;
}

/// Example files for the pictures. The names are made up.
Future<TestLibrary> exampleLibrary() async {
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
