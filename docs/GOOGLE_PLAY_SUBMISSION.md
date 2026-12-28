# Google Play submission

How to put Nizy PDF on Google Play. Rules were read on 28 December 2026; look at the linked pages again on the day. Only the owner publishes.

## Before you start

| Needed | State |
|---|---|
| Google Play developer account, verified | Owner |
| Upload key and signed App Bundle | Made, kept outside this repository. See [signing](BUILD_AND_DEPLOYMENT.md#signing) |
| Public contact email | Owner. Goes into `lib/app/app_links.dart` and [PRIVACY_POLICY.md](PRIVACY_POLICY.md) before the final build |
| Web address of the privacy policy | See [below](#privacy-policy-address) |
| Final application ID | `com.diiosolns.nizypdf`. **It can never change after the first upload** |
| Kiswahili read by a fluent speaker | Owner. Includes the store texts in `store/google-play/sw` |
| Try on a real phone | Owner, with the lists in [TEST_PLAN.md](TEST_PLAN.md) |
| European consent message and approval of real ads | Owner, at the end. See [ADMOB_INTEGRATION.md](ADMOB_INTEGRATION.md#switching-to-real-ads) |

## Order of work

1. **Create the app** in Play Console: name `Nizy PDF`, language English (United States), app, free. A free app cannot become a paid one later.
2. **Internal testing:** upload the `.aab` file and add your own Google account as a tester. This is the quickest way to try the app from the store. Accept Play App Signing with a key made by Google.
3. **Fill in** the store listing and App content, as below.
4. **Closed testing.** A personal account created after 13 November 2023 needs [at least 12 testers who stay in for 14 days without a break](https://support.google.com/googleplay/android-developer/answer/14151465) before it can apply for production. Organisation accounts do not. The build with test ads is right for this.
5. **Real ads**, after approval. Raise the number behind the `+` in `pubspec.yaml`, build again, and test that build in a testing track too.
6. **Apply for production**, choose countries, and send for review. Start with a staged rollout, such as 20%.
7. After publishing: fill in `playStore` in `lib/app/app_links.dart`, so that Rate and Share appear in the next version. Link the app in AdMob.

Do not release the build with test ads to production. It works, but earns nothing and shows "Test Ad" to everyone.

## Store listing

Texts and pictures are in `store/google-play`, in English (`en-US`) and Kiswahili (`sw`). `test/store/listing_test.dart` checks the lengths.

| Field | File |
|---|---|
| App name, 30 characters | `title.txt` |
| Short description, 80 | `short_description.txt` |
| Full description, 4,000 | `full_description.txt` |
| Release notes, 500 | `release_notes.txt` |
| Icon, 512 x 512 | `branding/play-store-icon-512.png` |
| Feature graphic, 1024 x 500 | `images/featureGraphic.png` |
| Phone screenshots, 1080 x 1920 | `images/phoneScreenshots` |
| Tablet screenshots, 1440 x 2560, for the 7-inch and the 10-inch field | `images/tenInchScreenshots` |

Category: **Productivity**. Contact email: required and public. Website: needed for `app-ads.txt` once real ads run.

The screenshots are drawn by the app's own code with made-up files, on a computer and not on a phone, so they have no status bar.

Descriptions of the pictures for screen readers (140 characters at most):

| Picture | Text |
|---|---|
| Feature graphic | Nizy PDF. Two sheets of paper beside the words: Read PDFs. Merge, split, compress. All on your phone. |
| `1_home` | Home with the Open PDF button, the file being read, and recent files with a picture of their first page |
| `2_reader` | A PDF page with a page slider and buttons for pages, search, bookmark, low light and view |
| `3_search` | Search inside a PDF with the matches highlighted, and arrows to the next one |
| `4_tools` | Seven tools: merge, split, extract, images to PDF, rotate, remove pages and compress |
| `5_merge` | Two PDFs in a list that can be put in order before merging |
| `6_remove_pages` | Page pictures with page 2 marked for removal |
| `7_dark` | Home in the dark theme |

## App content

| Question | Answer |
|---|---|
| Privacy policy | The web address |
| Ads | Yes, the app contains ads |
| App access | All functions are available without special access |
| Content rating | Category for utilities and tools. No to violence, sexual content, language, drugs and gambling. No contact between users, no sharing of location, no purchases |
| Target audience | 18 and over is the simplest choice. Including children brings the rules of the Families policy for ads |
| News, health, finance, government | No |
| Advertising ID | Yes, used for advertising or marketing, analytics, and fraud prevention |

## Data safety

The app's own code sends nothing. The answers come from [what Google says its ads SDK collects](https://developers.google.com/admob/android/privacy/play-data-disclosure), and from [Google Play's definitions](https://support.google.com/googleplay/android-developer/answer/10787469), under which data sent by an SDK counts. They are a proposal; the owner confirms them.

- Does the app collect or share data: **yes**
- Encrypted in transit: **yes**
- Can users ask for deletion: **no**. There is no account, and the developer holds no data. The advertising ID can be reset or deleted in Android.

| Data type | Collected | Shared | Purposes |
|---|---|---|---|
| Location: approximate, from the IP address | Yes | Yes | Advertising, analytics, fraud prevention |
| App activity: app interactions | Yes | Yes | Advertising, analytics, fraud prevention |
| App info and performance: crash logs, diagnostics | Yes | Yes | Advertising, analytics, fraud prevention |
| Device or other IDs | Yes | Yes | Advertising, analytics, fraud prevention |

For each: not processed only for a moment, and collection is required, because the app has no switch that turns ads off.

**Files and docs: not collected.** They are handled only on the phone. Sharing and saving are started by the user.

## Privacy policy address

Google asks for a [public web page, not a PDF, that names a contact](https://support.google.com/googleplay/android-developer/answer/10144311). The policy does not name one yet.

The simplest address is this file on GitHub once it is on `main`:
`https://github.com/diiosolns/nizy_pdf/blob/main/docs/PRIVACY_POLICY.md`

It works only while the repository is public. GitHub Pages or a website of your own looks tidier and can also hold `app-ads.txt`, which has to be at the top level of the website named in the store.

## Permissions a reviewer may ask about

None that the user is asked for. Those of the ads SDK are explained in [ADMOB_INTEGRATION.md](ADMOB_INTEGRATION.md#permissions).
