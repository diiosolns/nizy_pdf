import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/documents/document_source.dart';
import 'package:nizy_pdf/data/pdf/pdf_engine.dart';

import '../support/library.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<OpenPdf> open(File file, {String? password}) async {
    final document = await PdfEngine().open(
      FileSource(file.path),
      askPassword: () async => password,
    );
    addTearDown(document.close);
    return document;
  }

  bool lying(OpenPdf document) =>
      document.pdf.pages.every((page) => page.width > page.height);

  test('reads what the author allows', () async {
    final free = await open(handbook);
    expect((free.allowsCopying, free.allowsPrinting), (true, true));
    final closed = await open(restricted);
    expect((closed.allowsCopying, closed.allowsPrinting), (false, false));
    expect(closed.locked, isFalse);
  });

  test('tells a scan from text', () async {
    expect(await (await open(handbook)).hasText(), isTrue);
    expect(await (await open(scan)).hasText(), isFalse);
    expect(await (await open(scan)).hasText(near: 2), isFalse);
  });

  test('turns the view and back', () async {
    final document = await open(handbook);
    await document.turn(1);
    expect(lying(document), isTrue);
    await document.turn(2);
    expect(lying(document), isFalse);
    await document.turn(3);
    expect(lying(document), isTrue);
    await document.turn(0);
    expect(lying(document), isFalse);
  });

  test('an unlocked copy is not turned, and the view stays turned', () async {
    final folder = Directory.systemTemp.createTempSync('nizy');
    addTearDown(() => folder.deleteSync(recursive: true));
    final document = await open(lockedPdf, password: 'siri');
    expect(document.locked, isTrue);
    await document.turn(1);
    final copy = File('${folder.path}/copy.pdf');
    await document.writeUnlocked(copy.path);
    expect(lying(document), isTrue);
    final unlocked = await open(copy);
    expect(unlocked.locked, isFalse);
    expect(unlocked.pageCount, 2);
    expect(lying(unlocked), isFalse);
    expect(await unlocked.hasText(), isTrue);
  });
}
