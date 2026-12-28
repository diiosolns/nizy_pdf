import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_links.dart';
import '../../app/theme/app_theme.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/app_localizations.dart';

/// The parts of the privacy policy. `docs/PRIVACY_POLICY.md` holds the same
/// words, and a test compares them.
List<({String title, String body})> privacyPolicy(
  AppLocalizations l10n, {
  String? contactEmail,
}) => [
  (title: l10n.privacyShortTitle, body: l10n.privacyShortBody),
  (title: l10n.privacyKeptTitle, body: l10n.privacyKeptBody),
  (title: l10n.privacyPasswordsTitle, body: l10n.privacyPasswordsBody),
  (title: l10n.privacySentTitle, body: l10n.privacySentBody),
  (title: l10n.privacyAccessTitle, body: l10n.privacyAccessBody),
  (title: l10n.privacyAdsTitle, body: l10n.privacyAdsBody),
  (title: l10n.privacyDeleteTitle, body: l10n.privacyDeleteBody),
  if (contactEmail != null)
    (
      title: l10n.privacyContactTitle,
      body: l10n.privacyContactBody(contactEmail),
    ),
];

/// Part of the app, so it can be read without a connection.
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final parts = privacyPolicy(
      l10n,
      contactEmail: ref.watch(appLinksProvider).contactEmail,
    );
    return Scaffold(
      body: PageFrame(
        title: l10n.privacyPolicy,
        leading: const BackButton(),
        slivers: [
          SliverList.list(
            children: [
              Text(l10n.privacyChanged, style: text.bodySmall),
              for (final part in parts) ...[
                const SizedBox(height: Space.xl),
                Semantics(
                  header: true,
                  child: Text(part.title, style: text.titleMedium),
                ),
                const SizedBox(height: Space.xs),
                Text(part.body, style: text.bodyLarge),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
