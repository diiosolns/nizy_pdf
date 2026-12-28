import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/ads/ad_slot.dart';
import '../../core/documents/document_actions.dart';
import '../../core/documents/sort_sheet.dart';
import '../../core/widgets/document_tiles.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/message_view.dart';
import '../../core/widgets/page_frame.dart';
import '../../data/documents/document_repository.dart';
import '../../data/settings/settings_repository.dart';
import '../../l10n/app_localizations.dart';

/// Documents with a star, also those no longer in the recent list.
class FavouritesScreen extends ConsumerStatefulWidget {
  const FavouritesScreen({super.key});

  @override
  ConsumerState<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends ConsumerState<FavouritesScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // "Today" can become "Yesterday" while away. Home checks the files.
    _lifecycle = AppLifecycleListener(onShow: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(documentsProvider);
    if (list.hasError) {
      return MessageView(
        title: l10n.listFailedTitle,
        body: l10n.listFailedBody,
      );
    }
    final documents = list.value;
    if (documents == null) return const SizedBox.expand();

    final favourites = ref
        .watch(documentSortProvider)
        .apply(documents.where((document) => document.isFavourite));
    final now = DateTime.now();
    return PageFrame(
      title: l10n.tabFavourites,
      // Google allows ads only beside content.
      banner: favourites.isEmpty
          ? null
          : const AdSlot(route: Routes.favourites),
      actions: [
        if (favourites.isNotEmpty) ...[
          IconButton(
            onPressed: () => context.push(Routes.search),
            tooltip: l10n.search,
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            onPressed: () => showSortSheet(context),
            tooltip: l10n.sort,
            icon: const Icon(Icons.swap_vert_rounded),
          ),
        ],
      ],
      slivers: [
        if (favourites.isEmpty)
          EmptyState(
            illustration: Icon(
              Icons.star_outline_rounded,
              size: 72,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
            title: l10n.favouritesEmptyTitle,
            body: l10n.favouritesEmptyBody,
          )
        else
          SliverList.separated(
            itemCount: favourites.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => DocumentRow(
              document: favourites[index],
              now: now,
              onOpen: (document) => openDocument(context, document),
              onMore: (document) => showDocumentMenu(context, ref, document),
              onFind: (document) => findDocument(context, ref, document.id),
            ),
          ),
      ],
    );
  }
}
