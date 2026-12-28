import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Addresses outside the app. Settings hides whatever is not filled in.
class AppLinks {
  const AppLinks({this.contactEmail, this.playStore, this.appStore});

  final String? contactEmail;

  /// `https://play.google.com/store/apps/details?id=...`, once published.
  final String? playStore;

  /// `https://apps.apple.com/app/id...`, once published.
  final String? appStore;

  bool get _isApple => defaultTargetPlatform == TargetPlatform.iOS;

  /// The app's page in this phone's store.
  String? get store => _isApple ? appStore : playStore;

  /// Where to rate the app. Google Play does that on the page itself.
  String? get rating => switch (store) {
    final page? when _isApple => '$page?action=write-review',
    final page => page,
  };
}

/// Fill these in when the owner has decided on them.
final appLinksProvider = Provider<AppLinks>((ref) => const AppLinks());
