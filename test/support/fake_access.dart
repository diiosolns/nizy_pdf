import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:nizy_pdf/data/documents/document_access.dart';
import 'package:nizy_pdf/data/documents/document_failure.dart';
import 'package:nizy_pdf/data/documents/document_source.dart';

final _open = DynamicLibrary.process()
    .lookupFunction<
      Int Function(Pointer<Utf8>, Int),
      int Function(Pointer<Utf8>, int)
    >('open');

/// A real read-only file descriptor, as Android would hand over.
DescriptorSource openDescriptor(File file) {
  final path = file.path.toNativeUtf8();
  final descriptor = _open(path, 0);
  malloc.free(path);
  return DescriptorSource(descriptor, file.lengthSync());
}

class FakeFile {
  FakeFile(
    this.file,
    this.name, {
    this.persistent = true,
    this.stream = false,
    this.canRename = false,
    this.modified,
  });

  File file;
  String name;
  bool persistent;

  /// A provider that cannot seek.
  bool stream;
  bool canRename;
  DateTime? modified;
  bool revoked = false;
}

/// Other apps' files, held on disk by the test.
class FakeAccess implements DocumentAccess {
  final files = <String, FakeFile>{};
  final shared = <String>[];
  final released = <String>[];

  /// What reached the print screen.
  final printed = <({String name, int pages, List<int> bytes})>[];
  bool canPrint = true;
  final _incoming = StreamController<void>.broadcast();
  String? nextPick;
  String? _waiting;
  bool storageFull = false;

  FakeFile _file(String uri) {
    final file = files[uri];
    if (file == null) throw const DocumentFailure(DocumentProblem.notFound);
    if (file.revoked) throw const DocumentFailure(DocumentProblem.accessLost);
    return file;
  }

  void send(String uri) {
    _waiting = uri;
    _incoming.add(null);
  }

  @override
  Future<String?> pick() async => nextPick;

  /// The next answer of [pickMany].
  List<String> nextPicks = [];

  @override
  Future<List<String>> pickMany() async => nextPicks;

  @override
  Stream<void> get incoming => _incoming.stream;

  @override
  Future<String?> takeIncoming() async {
    final uri = _waiting;
    _waiting = null;
    return uri;
  }

  @override
  Future<DocumentDetails> describe(DocumentLocation location) async {
    final file = _file(location.uri);
    return DocumentDetails(
      location: location,
      name: file.name,
      sizeBytes: file.file.lengthSync(),
      modified: file.modified,
      persistent: file.persistent,
      canRename: file.canRename,
    );
  }

  @override
  Future<DocumentSource?> open(DocumentLocation location) async {
    final file = _file(location.uri);
    return file.stream ? null : openDescriptor(file.file);
  }

  @override
  Future<void> copyTo(DocumentLocation location, String path) async {
    final file = _file(location.uri).file;
    if (storageFull) {
      File(path).writeAsStringSync('half');
      throw const DocumentFailure(DocumentProblem.lowStorage);
    }
    file.copySync(path);
  }

  @override
  Future<List<bool?>> exists(List<DocumentLocation> locations) async => [
    for (final location in locations)
      files.containsKey(location.uri) && !files[location.uri]!.revoked,
  ];

  @override
  Future<DocumentDetails> rename(DocumentLocation location, String name) async {
    final file = _file(location.uri)..name = name;
    // Android's file provider puts the name in the address.
    files.remove(location.uri);
    files['content://files/$name'] = file;
    return describe(DocumentLocation('content://files/$name'));
  }

  @override
  Future<void> share(DocumentLocation location, String name) async =>
      shared.add('${location.uri} as $name');

  @override
  Future<void> shareFile(String path, String name) async =>
      shared.add('copy as $name');

  @override
  Future<void> print(
    DocumentLocation location,
    String name, {
    required int pageCount,
  }) => printFile(_file(location.uri).file.path, name, pageCount: pageCount);

  @override
  Future<void> printFile(
    String path,
    String name, {
    required int pageCount,
  }) async {
    if (!canPrint) throw const DocumentFailure(DocumentProblem.cannotPrint);
    printed.add((
      name: name,
      pages: pageCount,
      bytes: File(path).readAsBytesSync(),
    ));
  }

  /// Copies saved outside the app, by name.
  final saved = <String, List<int>>{};

  @override
  Future<bool> saveFile(String path, String name) async {
    saved[name] = File(path).readAsBytesSync();
    return true;
  }

  int? free;

  @override
  Future<int?> freeSpace(String folder) async => free;

  @override
  Future<void> release(DocumentLocation location) async =>
      released.add(location.uri);
}
