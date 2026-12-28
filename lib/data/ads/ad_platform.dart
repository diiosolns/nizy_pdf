import 'package:flutter/widgets.dart';

/// Shows a loaded consent form and ends when it is closed.
typedef ConsentForm = Future<void> Function();

/// An ad that has arrived. Take [view] off the screen before [dispose].
class LoadedBanner {
  const LoadedBanner({required this.view, required this.dispose});

  final Widget view;
  final VoidCallback dispose;
}

/// What the app needs from an advertising SDK. Any call can fail, most often
/// because there is no connection.
abstract interface class AdPlatform {
  /// Asks whether consent rules apply here. Needed once in every run.
  Future<void> updateConsent();

  /// Whether the user still has to be asked.
  Future<bool> consentNeeded();

  Future<ConsentForm> loadConsentForm();

  Future<bool> canRequestAds();

  /// Whether the user must be able to change the answer later.
  Future<bool> choicesRequired();

  Future<void> showChoices();

  Future<void> initialize();

  /// The size of a banner of this [width], or null when none fits.
  Future<Size?> bannerSize(int width);

  Future<LoadedBanner> loadBanner(Size size);
}
