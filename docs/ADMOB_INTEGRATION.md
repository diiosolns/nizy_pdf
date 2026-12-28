# Advertising

The app shows one banner from Google AdMob on Tools and one on Favourites, never both at once. All IDs are Google's public test IDs. Real ads need the owner's IDs and explicit approval.

## Where ads appear

| Screen | Ad |
|---|---|
| Tools overview | One banner under the title |
| Favourites | One banner under the title, only when the list has documents |
| Home, Settings, search, privacy policy | None |
| Reader, password prompt, every tool, Files you made | None |

- The banner stays in place while the list scrolls. It is 16 points or more below the title buttons and 24 points above the first card. AdMob [discourages](https://support.google.com/admob/answer/6275345) the usual place between content and the bottom tabs.
- Its height is reserved as soon as the tab opens, so an ad that arrives late moves nothing. Without an ad the space closes, and the app does not try again for five minutes.
- There is none on a screen lower than 480 points, such as a phone held sideways.
- The ad is freed when the user opens a document, a tool, another tab or another app. Nothing loads or refreshes behind the reader. Coming back loads a new one.
- Not built: interstitials, rewarded ads, app-open ads and native ads. The brief allows native ads only after a review.

## How it works

| File | Task |
|---|---|
| `lib/data/ads/ad_config.dart` | Ad unit IDs for each platform |
| `lib/data/ads/ad_service.dart` | Order of consent, start and loading; what happens after a failure |
| `lib/data/ads/google_ad_platform.dart` | The only file that uses `google_mobile_ads` |
| `lib/core/ads/ad_slot.dart` | The place on a screen; knows when it is in front |

Nothing about ads runs at the start of the app. When Tools or Favourites has been in front for half a second:

1. The consent SDK checks whether rules apply here, once in every run.
2. If the user has to be asked, the form is loaded. It opens only if the tab is still in front and no sheet or question is open.
3. If the consent SDK allows requests, Google Mobile Ads starts and one banner is requested.

Every step can fail without a message. Offline, an answer from an earlier run still counts.

`test/features/ads_test.dart` checks that the reader, the tools, Home and Settings have no ad and cause no ad request, and that only the two tabs contain the ad place.

## Consent

- [Google's consent SDK](https://developers.google.com/admob/flutter/privacy) comes with the package. The message itself is written in AdMob, under Privacy and messaging, and needs the owner's account.
- **Ad privacy choices** appears in Settings only where the consent SDK says it is required.
- **iOS tracking permission:** the app does not ask for it, so Apple does not give it the advertising ID. For that reason `Info.plist` has no `NSUserTrackingUsageDescription`. Do not publish an IDFA message in AdMob without adding that text and its translations first.

To see the form on a phone outside Europe, start the app once and look in the log for the test device ID that the consent SDK prints. Then run `flutter run --dart-define=NIZY_CONSENT_TEST_DEVICE=<ID>`. Never use this in a store build.

## What data Google receives

From Google's own statements for [Android](https://developers.google.com/admob/android/privacy/play-data-disclosure) and [iOS](https://developers.google.com/admob/ios/privacy/data-disclosure), read in December 2026:

| Data | Used for |
|---|---|
| IP address, which shows the rough location | Ads, analytics, preventing fraud |
| App starts, taps, video views, ads seen | Ads, analytics, preventing fraud |
| Start time, freezes, energy use, crash logs | Improving the SDK, analytics, ads |
| Android advertising ID, app set ID; on iOS other device identifiers | Ads, analytics, preventing fraud |

It is encrypted on the way. The answers for the stores are in [GOOGLE_PLAY_SUBMISSION.md](GOOGLE_PLAY_SUBMISSION.md#data-safety) and [APP_STORE_SUBMISSION.md](APP_STORE_SUBMISSION.md#app-privacy).

The app adds nothing to a request: no keywords, no address, nothing about documents. Ads are limited to those rated G, for all ages.

## Permissions

Until Phase 7 the release app could not use the internet. On Android the advertising SDK adds: `INTERNET`, `ACCESS_NETWORK_STATE`, `AD_ID`, three `ACCESS_ADSERVICES_*` permissions, `WAKE_LOCK` and `FOREGROUND_SERVICE`. Android grants all of them without asking the user. Google Play asks the owner to declare the use of the advertising ID.

## Banner size

The app uses the standard anchored adaptive banner, at most 15% of the screen height. Google has marked that call as deprecated in favour of a larger banner. The larger one takes too much room above a list on a small phone. When Google removes the call, `bannerSize` and `loadBanner` in `google_ad_platform.dart` are the places to change.

## Switching to real ads

The owner has given the IDs for Android and iOS, which are kept outside this public repository. Still open: the European consent message, which the owner will write in AdMob at the end, and the approval. On iOS the [question about tracking](APP_STORE_SUBMISSION.md#decide-first) has to be settled too. Then:

1. In AdMob, write and publish the European consent message for both apps.
2. Set `nizy.admobAppId` in `android/gradle.properties` and `NIZY_ADMOB_APP_ID` in `ios/Flutter/App.xcconfig`.
3. Set the two units in `AdConfig`.
4. Change the test "every ad ID is one of Google's test IDs", which fails on purpose at this point.
5. Publish [app-ads.txt](https://support.google.com/admob/answer/10564477) on the developer website named in the stores.
6. Compare `SKAdNetworkItems` in `Info.plist` with [Google's current list](https://developers.google.com/admob/ios/quick-start).

Register your own phones as test devices in AdMob before opening an app with real ads. Tapping your own ads can close the account.

## Removing ads later

The two screens pass an `AdSlot` to their frame. Without it they look as they did before, and nothing else depends on ads.
