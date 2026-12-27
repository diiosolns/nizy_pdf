import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:pdfrx/pdfrx.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Every test has its own database.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  // There is no platform to ask for a folder.
  Pdfrx.cacheDirectoryPath = Directory.systemTemp.path;
  await testMain();
}
