import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ad_config.dart';
import 'ad_platform.dart';
import 'google_ad_platform.dart';

/// Owns consent, the start of the advertising SDK, and loading a banner.
///
/// Nothing happens until a screen asks. Problems stay in here: without a
/// connection, consent or an ad, the screen simply has none.
class AdService {
  AdService(this._platform, {this._clock = DateTime.now});

  final AdPlatform _platform;
  final DateTime Function() _clock;

  /// How long screens stop asking after a failure.
  static const pause = Duration(minutes: 5);

  Future<bool>? _consentUpdate;
  Future<void>? _start;
  DateTime? _failedAt;
  final _sizes = <int, Size?>{};

  /// Whether a screen should make room for an ad.
  bool get isWorthTrying => switch (_failedAt) {
    null => true,
    final failed => _clock().difference(failed) >= pause,
  };

  /// The room a banner needs, known before there is one.
  Future<Size?> bannerSize(int width) async {
    if (_sizes.containsKey(width)) return _sizes[width];
    try {
      return _sizes[width] = await _platform.bannerSize(width);
    } on Object {
      return null;
    }
  }

  /// Asks for consent where the law wants it, then loads an ad.
  ///
  /// [mayAsk] and [isWanted] are read again after every wait, because the user
  /// may have opened a document by then. Null means no ad.
  Future<LoadedBanner?> loadBanner(
    Size size, {
    required bool Function() mayAsk,
    required bool Function() isWanted,
  }) async {
    try {
      await _updateConsent();
      if (!isWanted()) return null;
      if (await _platform.consentNeeded()) {
        final show = await _platform.loadConsentForm();
        if (!isWanted() || !mayAsk()) return null;
        await show();
      }
      if (await _platform.canRequestAds()) {
        await _initialize();
        if (!isWanted()) return null;
        final banner = await _platform.loadBanner(size);
        _failedAt = null;
        if (isWanted()) return banner;
        banner.dispose();
        return null;
      }
    } on Object {
      // Offline, no ad to show, or the form failed. All of them mean no ad.
    }
    _failedAt = _clock();
    return null;
  }

  /// Whether Settings has to offer [showChoices].
  Future<bool> choicesRequired() async {
    try {
      return await _updateConsent() && await _platform.choicesRequired();
    } on Object {
      return false;
    }
  }

  /// Lets the user change the answer. Fails without a connection.
  Future<void> showChoices() async {
    await _platform.showChoices();
    // The new answer may allow ads.
    _failedAt = null;
  }

  /// False when it failed. The next call then tries again. An answer from an
  /// earlier run still counts, so ads do not depend on this.
  Future<bool> _updateConsent() => _consentUpdate ??= _platform
      .updateConsent()
      .then((_) => true)
      .onError((_, _) {
        _consentUpdate = null;
        return false;
      });

  Future<void> _initialize() =>
      _start ??= _platform.initialize().onError((error, stack) {
        _start = null;
        Error.throwWithStackTrace(error!, stack);
      });
}

final adServiceProvider = Provider<AdService>(
  (ref) => AdService(const GoogleAdPlatform(AdConfig.current)),
);

/// Whether Settings shows the ad choices.
final adChoicesProvider = FutureProvider<bool>(
  (ref) => ref.watch(adServiceProvider).choicesRequired(),
);
