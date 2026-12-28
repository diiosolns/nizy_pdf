import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/documents/document_repository.dart';
import '../data/tools/pdf_tool.dart';
import '../features/favourites/favourites_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/search_screen.dart';
import '../features/reader/reader_controller.dart';
import '../features/reader/reader_screen.dart';
import '../features/settings/privacy_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/tools/outputs_screen.dart';
import '../features/tools/tool_screen.dart';
import '../features/tools/tools_screen.dart';
import 'app_shell.dart';
import 'routes.dart';

/// Where the app starts. `main` changes it when another app opened a file.
final initialLocationProvider = Provider<String>((ref) => Routes.home);

/// The reader, the tools and search sit beside the shell, not inside it, so that they
/// cover the tabs.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.watch(initialLocationProvider),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          _branch(Routes.home, const HomeScreen()),
          _branch(Routes.favourites, const FavouritesScreen()),
          _branch(Routes.tools, const ToolsScreen()),
          _branch(Routes.settings, const SettingsScreen()),
        ],
      ),
      GoRoute(
        path: Routes.search,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: Routes.privacy,
        builder: (context, state) => const PrivacyScreen(),
      ),
      GoRoute(
        path: Routes.outputs,
        builder: (context, state) => const OutputsScreen(),
      ),
      GoRoute(
        path: Routes.toolPath,
        redirect: (context, state) => _tool(state) == null ? Routes.home : null,
        builder: (context, state) => ToolScreen(tool: _tool(state)!),
      ),
      GoRoute(
        path: Routes.reader,
        redirect: (context, state) =>
            _target(state) == null ? Routes.home : null,
        builder: (context, state) {
          final target = _target(state)!;
          return ReaderScreen(key: ValueKey(target), target: target);
        },
      ),
    ],
  );
  // While the app runs, a file from another app replaces what is on screen.
  final access = ref.watch(documentAccessProvider);
  final incoming = access.incoming.listen((_) async {
    final uri = await access.takeIncoming();
    if (uri != null) router.go(Routes.file(uri));
  });
  ref
    ..onDispose(incoming.cancel)
    ..onDispose(router.dispose);
  return router;
});

PdfTool? _tool(GoRouterState state) =>
    PdfTool.values.asNameMap()[state.pathParameters['tool']];

ReaderTarget? _target(GoRouterState state) {
  final values = state.uri.queryParameters;
  if (int.tryParse(values['id'] ?? '') case final id?) return ListedTarget(id);
  if (values['uri'] case final uri?) return FileTarget(uri);
  return null;
}

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);
