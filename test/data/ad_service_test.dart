import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart' show AdRequest;
import 'package:nizy_pdf/data/ads/ad_config.dart';
import 'package:nizy_pdf/data/ads/ad_platform.dart';
import 'package:nizy_pdf/data/ads/ad_service.dart';
import 'package:nizy_pdf/data/ads/google_ad_platform.dart';

import '../support/fake_ads.dart';

void main() {
  const size = Size(360, 56);
  late FakeAds ads;
  late DateTime now;
  late AdService service;

  setUp(() {
    ads = FakeAds();
    now = DateTime(2027);
    service = AdService(ads, clock: () => now);
  });

  Future<LoadedBanner?> load({
    bool Function()? mayAsk,
    bool Function()? isWanted,
  }) => service.loadBanner(
    size,
    mayAsk: mayAsk ?? () => true,
    isWanted: isWanted ?? () => true,
  );

  test(
    'asks for consent before the SDK starts or an ad is requested',
    () async {
      ads.needsConsent = true;
      expect(await load(), isNotNull);
      expect(ads.calls, ['consent', 'load form', 'show form', 'start', 'ad']);
    },
  );

  test('checks consent and starts the SDK once in a run', () async {
    await load();
    await load();
    expect(ads.calls, ['consent', 'start', 'ad', 'ad']);
  });

  test('no permission means no SDK and no request', () async {
    ads.mayRequest = false;
    expect(await load(), isNull);
    expect(ads.calls, ['consent']);
  });

  test('offline without an earlier answer: nothing is requested', () async {
    ads
      ..offline = true
      ..mayRequest = false;
    expect(await load(), isNull);
    expect(ads.calls, ['consent']);
  });

  test('a form that cannot load blocks ads', () async {
    ads
      ..offline = true
      ..needsConsent = true;
    expect(await load(), isNull);
    expect(ads.calls, ['consent', 'load form']);
  });

  test('a failed consent check is repeated the next time', () async {
    ads.offline = true;
    await load();
    ads.offline = false;
    ads.calls.clear();
    expect(await load(), isNotNull);
    expect(ads.calls.first, 'consent');
  });

  test('screens stop making room for a while after a failure', () async {
    ads.noAd = true;
    expect(service.isWorthTrying, isTrue);
    await load();
    expect(service.isWorthTrying, isFalse);
    now = now.add(AdService.pause);
    expect(service.isWorthTrying, isTrue);
  });

  test('does not show the form when the user has moved on', () async {
    ads.needsConsent = true;
    expect(
      await load(isWanted: () => !ads.calls.contains('load form')),
      isNull,
    );
    expect(await load(mayAsk: () => false), isNull);
    expect(ads.calls, isNot(contains('show form')));
    expect(ads.calls, isNot(contains('ad')));
  });

  test('an ad that comes too late is freed', () async {
    expect(await load(isWanted: () => !ads.calls.contains('ad')), isNull);
    expect(ads.calls.last, 'ad');
    expect(ads.live, 0);
  });

  test('choices are offered only where they are required', () async {
    expect(await service.choicesRequired(), isFalse);
    ads.offersChoices = true;
    expect(await service.choicesRequired(), isTrue);
  });

  test('an ad request carries nothing about the user or the documents', () {
    expect(GoogleAdPlatform.request, const AdRequest());
  });

  // Fails on purpose when real IDs are filled in. That needs the owner's
  // approval; see docs/ADMOB_INTEGRATION.md.
  test('every ad ID is one of Google\'s test IDs', () {
    const publisher = 'ca-app-pub-3940256099942544';
    expect(AdConfig.current.androidBanner, startsWith('$publisher/'));
    expect(AdConfig.current.iosBanner, startsWith('$publisher/'));
    for (final (path, key) in [
      ('android/gradle.properties', 'nizy.admobAppId'),
      ('ios/Flutter/App.xcconfig', 'NIZY_ADMOB_APP_ID'),
    ]) {
      expect(File(path).readAsStringSync(), contains('$key=$publisher~'));
    }
  });
}
