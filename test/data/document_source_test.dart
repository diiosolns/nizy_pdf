import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/documents/document_source.dart';

import '../support/fake_access.dart';

void main() {
  late File file;
  late Uint8List bytes;

  setUp(() {
    final folder = Directory.systemTemp.createTempSync('nizy');
    addTearDown(() => folder.deleteSync(recursive: true));
    bytes = Uint8List.fromList(
      List.generate(600 * 1024 + 7, (i) => (i * 31 + (i >> 8)) & 255),
    );
    file = File('${folder.path}/bytes')..writeAsBytesSync(bytes);
  });

  test('a descriptor reads any part and stops at the end', () {
    final source = openDescriptor(file);
    final buffer = Uint8List(100);
    expect(source.read(buffer, 5000, 100), 100);
    expect(buffer, bytes.sublist(5000, 5100));
    expect(source.read(buffer, bytes.length - 10, 100), 10);
    source.close();
    expect(source.read(buffer, 0, 100), -1);
  });

  test('a large part is read in pieces, and ends when closed', () async {
    final source = openDescriptor(file);
    final buffer = Uint8List(bytes.length + 50);
    expect(await source.read(buffer, 0, buffer.length), bytes.length);
    expect(buffer.sublist(0, bytes.length), bytes);
    final reading = source.read(buffer, 0, buffer.length);
    source.close();
    expect(await reading, -1);
  });

  test('both kinds of source give the same fingerprint', () async {
    final expected = sha256.convert(bytes).toString();
    final descriptor = openDescriptor(file);
    expect(await descriptor.fingerprint(), expected);
    descriptor.close();
    // A callback must not travel to the background isolate.
    final path = FileSource(file.path, onClose: () => file.path);
    expect(await path.fingerprint(), expected);
  });
}
