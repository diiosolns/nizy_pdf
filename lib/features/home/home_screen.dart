import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/documents/document_actions.dart';
import '../../core/documents/sort_sheet.dart';
import '../../core/widgets/message_view.dart';
import '../../data/documents/document_repository.dart';
import '../../data/documents/document_sort.dart';
import '../../data/documents/document_summary.dart';
import '../../data/settings/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import 'home_view.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Files can move, and "Today" can become "Yesterday", while away.
    _lifecycle = AppLifecycleListener(
      onShow: () {
        _checkFiles();
        setState(() {});
      },
    );
    _checkFiles();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _checkFiles() =>
      unawaited(ref.read(documentRepositoryProvider).refreshAvailability());

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(documentsProvider);
    if (list.hasError) {
      final l10n = AppLocalizations.of(context);
      return MessageView(
        title: l10n.listFailedTitle,
        body: l10n.listFailedBody,
      );
    }
    final documents = list.value;
    // An empty page for the moment it takes to read the list, so that the
    // welcome text never flashes.
    if (documents == null) return const SizedBox.expand();

    final recent = documents.where((document) => document.inHistory);
    final sort = ref.watch(documentSortProvider);
    final showGrid = ref.watch(showGridProvider);
    return HomeView(
      now: DateTime.now(),
      recent: sort.apply(recent),
      // Without resuming, the file would open on its first page.
      continueReading: ref.watch(resumeProvider)
          ? continueReading(recent)
          : null,
      showGrid: showGrid,
      onOpenPdf: () => pickAndOpen(context, ref),
      onOpen: (document) => openDocument(context, document),
      onMore: (document) => showDocumentMenu(context, ref, document),
      onFind: (document) => findDocument(context, ref, document.id),
      onSearch: () => context.push(Routes.search),
      onSort: () => showSortSheet(context),
      onToggleGrid: () => ref.read(showGridProvider.notifier).set(!showGrid),
    );
  }
}

/// The unfinished document that was opened last.
DocumentSummary? continueReading(Iterable<DocumentSummary> documents) =>
    DocumentSort.standard
        .apply(documents.where((document) => document.isUnfinished))
        .firstOrNull;
