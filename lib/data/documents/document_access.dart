import 'package:flutter/services.dart';

import 'document_failure.dart';
import 'document_source.dart';

/// Points at a file outside the app.
class DocumentLocation {
  const DocumentLocation(this.uri, [this.bookmark]);

  final String uri;

  /// iOS only: restores access after a restart.
  final Uint8List? bookmark;
}

/// What the platform says about a file.
class DocumentDetails {
  const DocumentDetails({
    required this.location,
    required this.name,
    this.sizeBytes,
    this.modified,
    this.persistent = false,
    this.canRename = false,
  });

  final DocumentLocation location;
  final String name;
  final int? sizeBytes;
  final DateTime? modified;

  /// Access lasts after the app restarts.
  final bool persistent;
  final bool canRename;
}

/// Files that belong to other apps or to the system. Throws [DocumentFailure].
abstract interface class DocumentAccess {
  /// Shows the system picker. Returns null when it is closed without a choice.
  Future<String?> pick();

  /// Like [pick], for any number of files. Empty when nothing was chosen.
  Future<List<String>> pickMany();

  /// Fires when [takeIncoming] may have a file from another app, and once on
  /// listening, for a file that came before.
  Stream<void> get incoming;

  /// The file another app asked to open, once.
  Future<String?> takeIncoming();

  Future<DocumentDetails> describe(DocumentLocation location);

  /// Returns null when the file is a stream that has to be copied first.
  Future<DocumentSource?> open(DocumentLocation location);

  Future<void> copyTo(DocumentLocation location, String path);

  /// True or false for each file, or null when it cannot be told.
  Future<List<bool?>> exists(List<DocumentLocation> locations);

  Future<DocumentDetails> rename(DocumentLocation location, String name);

  Future<void> share(DocumentLocation location, String name);

  Future<void> shareFile(String path, String name);

  /// Shows the system's print screen. Completes when the file is no longer
  /// needed, also when the user prints nothing.
  Future<void> print(
    DocumentLocation location,
    String name, {
    required int pageCount,
  });

  Future<void> printFile(String path, String name, {required int pageCount});

  /// Lets the user choose a place outside the app and writes a copy there.
  /// False when they close the screen. The system asks before replacing a file.
  Future<bool> saveFile(String path, String name);

  /// Free bytes where [folder] is, or null when the phone does not say.
  Future<int?> freeSpace(String folder);

  /// Gives up lasting access to a file the app no longer lists.
  Future<void> release(DocumentLocation location);
}

/// Talks to `DocumentAccess.kt` and `DocumentAccess.swift`.
class PlatformDocumentAccess implements DocumentAccess {
  PlatformDocumentAccess() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'incoming') _onIncoming?.call();
    });
  }

  static const _channel = MethodChannel('nizy_pdf/documents');

  void Function()? _onIncoming;

  @override
  Stream<void> get incoming => Stream.multi((listener) {
    _onIncoming = () => listener.add(null);
    listener.add(null);
    listener.onCancel = () => _onIncoming = null;
  });

  @override
  Future<String?> pick() => _call('pick');

  @override
  Future<List<String>> pickMany() async {
    final files = await _call<List<Object?>>('pickMany');
    return files?.cast<String>() ?? const [];
  }

  @override
  Future<String?> takeIncoming() => _call('takeIncoming');

  @override
  Future<DocumentDetails> describe(DocumentLocation location) async =>
      _details(await _call('describe', _arguments(location)));

  @override
  Future<DocumentSource?> open(DocumentLocation location) async {
    final result = await _call<Map<Object?, Object?>>(
      'open',
      _arguments(location),
    );
    return switch (result) {
      {'descriptor': final int descriptor, 'size': final int size} =>
        DescriptorSource(descriptor, size),
      {'path': final String path, 'token': final int token} => FileSource(
        path,
        onClose: () => _channel.invokeMethod<void>('close', {'token': token}),
      ),
      _ => null,
    };
  }

  @override
  Future<void> copyTo(DocumentLocation location, String path) =>
      _call('copy', {..._arguments(location), 'path': path});

  @override
  Future<List<bool?>> exists(List<DocumentLocation> locations) async {
    final result = await _call<List<Object?>>('exists', {
      'files': [for (final location in locations) _arguments(location)],
    });
    return result!.cast<bool?>();
  }

  @override
  Future<DocumentDetails> rename(
    DocumentLocation location,
    String name,
  ) async =>
      _details(await _call('rename', {..._arguments(location), 'name': name}));

  @override
  Future<void> share(DocumentLocation location, String name) =>
      _call('share', {..._arguments(location), 'name': name});

  @override
  Future<void> shareFile(String path, String name) =>
      _call('share', {'path': path, 'name': name});

  @override
  Future<void> print(
    DocumentLocation location,
    String name, {
    required int pageCount,
  }) => _call('print', {
    ..._arguments(location),
    'name': name,
    'pages': pageCount,
  });

  @override
  Future<void> printFile(String path, String name, {required int pageCount}) =>
      _call('print', {'path': path, 'name': name, 'pages': pageCount});

  @override
  Future<bool> saveFile(String path, String name) async =>
      await _call<bool>('save', {'path': path, 'name': name}) ?? false;

  @override
  Future<int?> freeSpace(String folder) => _call('freeSpace', {'path': folder});

  @override
  Future<void> release(DocumentLocation location) =>
      _call('release', _arguments(location));

  static Map<String, Object?> _arguments(DocumentLocation location) => {
    'uri': location.uri,
    'bookmark': location.bookmark,
  };

  static DocumentDetails _details(Map<Object?, Object?>? map) =>
      DocumentDetails(
        location: DocumentLocation(
          map!['uri']! as String,
          map['bookmark'] as Uint8List?,
        ),
        name: map['name']! as String,
        sizeBytes: map['size'] as int?,
        modified: switch (map['modified']) {
          final int millis => DateTime.fromMillisecondsSinceEpoch(
            millis,
            isUtc: true,
          ),
          _ => null,
        },
        persistent: map['persistent'] == true,
        canRename: map['canRename'] == true,
      );

  static Future<T?> _call<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      throw DocumentFailure(switch (error.code) {
        'not_found' => DocumentProblem.notFound,
        'access_lost' => DocumentProblem.accessLost,
        'low_storage' => DocumentProblem.lowStorage,
        'cannot_print' => DocumentProblem.cannotPrint,
        _ => DocumentProblem.unknown,
      });
    }
  }
}
