import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart' hide ConsentForm;
import 'package:google_mobile_ads/google_mobile_ads.dart'
    as sdk
    show ConsentForm;

import 'ad_config.dart';
import 'ad_platform.dart';

/// The only file that talks to Google Mobile Ads and its consent SDK.
class GoogleAdPlatform implements AdPlatform {
  const GoogleAdPlatform(this._config);

  final AdConfig _config;

  /// Nothing about the user or the documents may be added here.
  static const request = AdRequest();

  /// The ID of a test phone, which then sees the consent form as if it were in
  /// the EEA. For development: `--dart-define=NIZY_CONSENT_TEST_DEVICE=...`.
  static const _testDevice = String.fromEnvironment('NIZY_CONSENT_TEST_DEVICE');

  @override
  Future<void> updateConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(
        consentDebugSettings: _testDevice.isEmpty
            ? null
            : ConsentDebugSettings(
                debugGeography: DebugGeography.debugGeographyEea,
                testIdentifiers: [_testDevice],
              ),
      ),
      done.complete,
      done.completeError,
    );
    return done.future;
  }

  @override
  Future<bool> consentNeeded() async =>
      await ConsentInformation.instance.getConsentStatus() ==
      ConsentStatus.required;

  @override
  Future<ConsentForm> loadConsentForm() {
    final loaded = Completer<ConsentForm>();
    sdk.ConsentForm.loadConsentForm(
      (form) => loaded.complete(() async {
        final closed = Completer<void>();
        form.show(
          (error) =>
              error == null ? closed.complete() : closed.completeError(error),
        );
        try {
          await closed.future;
        } finally {
          unawaited(form.dispose());
        }
      }),
      loaded.completeError,
    );
    return loaded.future;
  }

  @override
  Future<bool> canRequestAds() => ConsentInformation.instance.canRequestAds();

  @override
  Future<bool> choicesRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  @override
  Future<void> showChoices() async {
    FormError? failure;
    await sdk.ConsentForm.showPrivacyOptionsForm((error) => failure = error);
    if (failure case final error?) throw error;
  }

  @override
  Future<void> initialize() async {
    // Suitable for everyone, because the app is.
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.g),
    );
    await MobileAds.instance.initialize();
  }

  @override
  Future<Size?> bannerSize(int width) async {
    // Its replacement is up to twice as tall, which is too much above a list
    // on a small phone.
    // ignore: deprecated_member_use
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      width,
    );
    return size == null
        ? null
        : Size(size.width.toDouble(), size.height.toDouble());
  }

  @override
  Future<LoadedBanner> loadBanner(Size size) async {
    final loaded = Completer<LoadedBanner>();
    final ad = BannerAd(
      adUnitId: _config.banner,
      size: AnchoredAdaptiveBannerAdSize(
        null,
        width: size.width.toInt(),
        height: size.height.toInt(),
        isLarge: false,
      ),
      request: request,
      listener: BannerAdListener(
        // Both are called again when the SDK replaces the ad after a while. A
        // failure then leaves the earlier ad in place.
        onAdLoaded: (ad) {
          if (loaded.isCompleted) return;
          loaded.complete(
            LoadedBanner(
              view: AdWidget(ad: ad as BannerAd),
              dispose: ad.dispose,
            ),
          );
        },
        onAdFailedToLoad: (ad, error) {
          if (loaded.isCompleted) return;
          ad.dispose();
          loaded.completeError(error);
        },
      ),
    );
    await ad.load();
    return loaded.future;
  }
}
