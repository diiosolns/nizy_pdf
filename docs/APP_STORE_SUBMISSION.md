# App Store submission

How to put Nizy PDF on the App Store. Rules were read on 28 December 2026; look at the linked pages again on the day. Only the owner submits.

**State:** the project is set up for an archive, and GitHub builds one without a signature on every pull request. The app has never run on an iPhone or simulator. Signing needs the owner's account and a Mac.

## Before you start

| Needed | State |
|---|---|
| Apple Developer Program membership | Owner |
| A Mac with Xcode 26 or later, [required since 28 April 2026](https://developer.apple.com/news/upcoming-requirements/) | Owner |
| Team ID, ten characters, from the membership page | Goes into `DEVELOPMENT_TEAM` in `ios/Flutter/App.xcconfig` |
| Bundle ID `com.diiosolns.nizypdf` registered to that team | Owner. It cannot change after the first upload |
| Support web address, and a public contact email in the app and policy | Owner |
| Tests on a real iPhone and iPad | Owner, with the lists in [TEST_PLAN.md](TEST_PLAN.md) |
| The two decisions [below](#decide-first) | Owner |

## Order of work

1. In App Store Connect, create the app: iOS, name from `name.txt`, English (U.S.), the bundle ID, and any SKU such as `nizypdf`.
2. On the Mac, sign in to Xcode with the Apple account, then:

   ```
   flutter pub get
   flutter build ipa --release --export-options-plist=ios/ExportOptions.plist
   ```

   The file is in `build/ios/ipa`. This command does not upload it.
3. Upload it with Apple's Transporter app.
4. Try it through **TestFlight** on an iPhone and an iPad.
5. Fill in the page below, choose the build and send it for review. Choose **manual release**, so that nothing appears by itself.
6. After publishing: fill in `appStore` in `lib/app/app_links.dart` and link the app in AdMob.

## Decide first

**1. Ads and tracking.** The app does not ask for tracking permission, so Google gets no advertising ID on iOS. Google's SDK still sends [other device identifiers for advertising](https://developers.google.com/admob/ios/privacy/data-disclosure). Apple calls it tracking when such data is linked with data from other companies for ads, and tracking needs the permission. Before real ads run on iOS, either ask Google only for non-personalised ads, or add the permission question with its texts. The first fits this app better and earns a little less. Neither is built yet.

**2. Encryption.** The PDF engine contains standard encryption (AES, RC4) to open locked PDFs. It is not part of iOS, so [Apple's table](https://developer.apple.com/help/app-store-connect/reference/app-information/export-compliance-documentation-for-encryption/) puts the app under "industry standard algorithm, not provided within the Apple operating system". That needs a French declaration only if the app is offered in France. Leaving out France at first avoids it. This is a legal statement by the owner, so `Info.plist` does not answer it, and App Store Connect asks at each upload.

## App Store page

Texts and pictures are in `store/app-store/en-US`. [Apple offers no Kiswahili page](https://developer.apple.com/help/app-store-connect/reference/app-store-localizations/); the app itself does have Kiswahili.

| Field | File |
|---|---|
| Name, 30 characters | `name.txt` |
| Subtitle, 30 | `subtitle.txt` |
| Promotional text, 170 | `promotional_text.txt` |
| Description, 4,000 | `description.txt` |
| Keywords, 100 bytes | `keywords.txt` |
| iPhone 6.9-inch screenshots, 1320 x 2868 | `screenshots/iphone-6.9` |
| iPad 13-inch screenshots, 2064 x 2752 | `screenshots/ipad-13` |

Category: Productivity, second choice Utilities. Price: free. "What's New" does not exist for a first version.

**The screenshots are drafts.** The app's own code draws them on Linux, with Android's font and without the clock at the top. Replace them with pictures from an iPhone and iPad or their simulators.

## App privacy

Proposed answers, for the owner to confirm once ads and tracking are decided. They come from [Google's list for its iOS SDK](https://developers.google.com/admob/ios/privacy/data-disclosure). The app's own code collects nothing.

| Data | Purposes |
|---|---|
| Coarse location, from the IP address | Third-party advertising, analytics |
| Device ID | Third-party advertising, analytics |
| Product interaction | Third-party advertising, analytics |
| Advertising data | Third-party advertising, analytics |
| Crash data | Analytics, app functionality |
| Performance data | Third-party advertising, analytics |

Linked to the user: Google's page calls performance data user-associated and does not say it for the others. Xcode's privacy report for the archive (Organizer, Generate Privacy Report) shows what the SDK's own file declares; use its answers. Used for tracking: only "no" if the app asks for non-personalised ads.

`ios/Runner/PrivacyInfo.xcprivacy` states what the app's own code uses: file dates, and free space before saving. The SQLite library in the app has no such file of its own. If Apple writes about it after the first upload, its message names what to add.

## Other questions

| Question | Answer |
|---|---|
| Age rating | No to all content questions; advertising: yes. |
| Made for Kids | No |
| Sign-in for the reviewer | Not needed |
| Content rights | No third-party content |
| Trader status in the EU | The owner states it. Without it the app cannot be offered there |

Notes for the reviewer:

> Nizy PDF reads and edits PDF files on the device. No account is needed. To try it, tap Open PDF and choose any PDF in Files. Ads can appear only on the Tools and Favourites tabs.
