import 'package:flutter/foundation.dart';

/// The banner's ad unit on each platform.
///
/// The app IDs belong to the platforms and are set there: `nizy.admobAppId` in
/// `android/gradle.properties` and `NIZY_ADMOB_APP_ID` in
/// `ios/Flutter/App.xcconfig`. See `docs/ADMOB_INTEGRATION.md`.
class AdConfig {
  const AdConfig({required this.androidBanner, required this.iosBanner});

  /// Google's public test units. They never earn or cost anything.
  static const test = AdConfig(
    androidBanner: 'ca-app-pub-3940256099942544/9214589741',
    iosBanner: 'ca-app-pub-3940256099942544/2435281174',
  );

  /// What the app uses. Change it only with the owner's approval.
  static const current = test;

  final String androidBanner;
  final String iosBanner;

  String get banner =>
      defaultTargetPlatform == TargetPlatform.iOS ? iosBanner : androidBanner;
}
