import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/app_localizations.dart';

/// Phase 5 adds the list, using the same rows as Home.
class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PageFrame(
      title: l10n.tabFavourites,
      slivers: [
        EmptyState(
          illustration: Icon(
            Icons.star_outline_rounded,
            size: 72,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
          title: l10n.favouritesEmptyTitle,
          body: l10n.favouritesEmptyBody,
        ),
      ],
    );
  }
}
