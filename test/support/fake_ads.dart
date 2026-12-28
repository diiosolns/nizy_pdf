import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/data/ads/ad_platform.dart';

/// Stands in for Google Mobile Ads. Change the fields to act as another phone.
class FakeAds implements AdPlatform {
  FakeAds({
    this.size = const Size(360, 56),
    this.view = const ColoredBox(color: Color(0xFFE2E8F0)),
  });

  /// What an ad looks like.
  final Widget view;

  /// Null means that no banner fits.
  Size? size;
  bool offline = false;
  bool noAd = false;

  /// Consent is still missing. Closing the form gives it.
  bool needsConsent = false;

  /// Without a connection, the SDK goes by the answer of an earlier run.
  bool mayRequest = true;
  bool offersChoices = false;

  /// How long each answer takes.
  Duration wait = Duration.zero;

  /// What was asked of the SDK, in order.
  final calls = <String>[];
  int live = 0;

  static const banner = Key('banner');

  Future<void> _reach(String call) async {
    calls.add(call);
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    if (offline) throw StateError('offline');
  }

  @override
  Future<void> updateConsent() => _reach('consent');

  @override
  Future<bool> consentNeeded() async => needsConsent;

  @override
  Future<ConsentForm> loadConsentForm() async {
    await _reach('load form');
    return () async {
      calls.add('show form');
      needsConsent = false;
    };
  }

  @override
  Future<bool> canRequestAds() async => mayRequest && !needsConsent;

  @override
  Future<bool> choicesRequired() async => offersChoices;

  @override
  Future<void> showChoices() => _reach('choices');

  @override
  Future<void> initialize() async => calls.add('start');

  @override
  Future<Size?> bannerSize(int width) async => size;

  @override
  Future<LoadedBanner> loadBanner(Size size) async {
    await _reach('ad');
    if (noAd) throw StateError('no ad');
    live++;
    return LoadedBanner(
      view: KeyedSubtree(key: banner, child: view),
      dispose: () => live--,
    );
  }
}
