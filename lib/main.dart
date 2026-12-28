import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/nizy_app.dart';
import 'app/router.dart';
import 'app/routes.dart';
import 'data/database/library_database.dart';
import 'data/documents/bookmark_repository.dart';
import 'data/documents/document_access.dart';
import 'data/documents/document_repository.dart';
import 'data/pdf/pdf_engine.dart';
import 'data/settings/settings_repository.dart';
import 'data/tools/tool_runner.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final access = PlatformDocumentAccess();
  // Read before the first frame, so the app never flashes the wrong theme or
  // Home on the way to a file from another app.
  final (preferences, support, cache, incoming) = await (
    SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: SettingsRepository.keys,
      ),
    ),
    getApplicationSupportDirectory(),
    getApplicationCacheDirectory(),
    access.takeIncoming(),
  ).wait;

  // Android and iOS leave this folder out of backups by its name.
  final library = Directory(p.join(support.path, 'library'));
  await library.create(recursive: true);
  final database = LibraryDatabase.file(
    File(p.join(library.path, 'library.sqlite')),
  );
  final documents = DocumentRepository(
    database: database,
    access: access,
    copies: Directory(p.join(library.path, 'copies')),
    thumbnails: Directory(p.join(cache.path, 'thumbnails')),
    printing: Directory(p.join(cache.path, 'printing')),
  );
  final engine = PdfEngine();
  final tools = ToolRunner(
    documents: documents,
    access: access,
    engine: engine,
    // Beside the finished files, so that moving one there is instant.
    working: Directory(p.join(library.path, 'working')),
  );
  // Before the first job can start.
  await tools.cleanUp();

  runApp(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          SettingsRepository(preferences),
        ),
        documentAccessProvider.overrideWithValue(access),
        documentRepositoryProvider.overrideWithValue(documents),
        pdfEngineProvider.overrideWithValue(engine),
        toolRunnerProvider.overrideWithValue(tools),
        bookmarkRepositoryProvider.overrideWithValue(
          BookmarkRepository(database),
        ),
        if (incoming != null)
          initialLocationProvider.overrideWithValue(Routes.file(incoming)),
      ],
      child: const NizyApp(),
    ),
  );
  unawaited(documents.cleanUp());
  unawaited(PdfEngine.cleanUp());
}
