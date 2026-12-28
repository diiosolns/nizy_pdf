import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';

/// Opens one of the app's own addresses in another app, or says that it cannot.
Future<void> openAddress(BuildContext context, Uri address) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = AppLocalizations.of(context).linkFailed;
  var opened = false;
  try {
    opened = await launchUrl(address, mode: LaunchMode.externalApplication);
  } on PlatformException {
    // Said below.
  }
  if (!opened) messenger.showSnackBar(SnackBar(content: Text(failed)));
}
