import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Other schemes could start something inside this app or on the phone.
const _allowed = {'http', 'https', 'mailto', 'tel'};

/// Shows where a link leads, and opens it in another app after a yes.
Future<void> openExternalLink(BuildContext context, Uri link) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  void say(String message) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  if (!_allowed.contains(link.scheme.toLowerCase())) {
    return say(l10n.linkBlocked);
  }
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(l10n.linkTitle),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.linkBody),
          const SizedBox(height: Space.s),
          Text(
            link.toString(),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.open),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  var opened = false;
  try {
    opened = await launchUrl(link, mode: LaunchMode.externalApplication);
  } on PlatformException {
    // Said below.
  }
  if (!opened) say(l10n.linkFailed);
}
