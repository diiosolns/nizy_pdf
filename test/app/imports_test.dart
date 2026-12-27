import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lib does not use the deprecated Material and Cupertino libraries', () {
    final old = RegExp(r'package:flutter/(material|cupertino)\.dart');
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => old.hasMatch(file.readAsStringSync()))
        .map((file) => file.path);
    expect(offenders, isEmpty);
  });
}
