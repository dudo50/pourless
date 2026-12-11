<p align="center">
  <img src="Pourless/Assets.xcassets/Logo.imageset/Logo.png" width="96" alt="Pourless app icon: a three-by-three grid of coloured dots">
</p>

<h1 align="center">Pourless: private alcohol tracker &amp; dry-day calendar for iPhone</h1>

<p align="center">
  A calm, offline drink tracker for iPhone, built with SwiftUI.<br>
  Log a dry day in one tap, count what you had on the others, and watch your months fill with colour.
</p>

<p align="center">
  <a href="https://github.com/dudo50/pourless/actions/workflows/build.yml"><img src="https://github.com/dudo50/pourless/actions/workflows/build.yml/badge.svg" alt="Build status"></a>
  <img src="https://img.shields.io/badge/iOS-18%2B-2F5D50?logo=apple" alt="iOS 18 or later">
  <img src="https://img.shields.io/badge/SwiftUI-100%25-5A957A?logo=swift&amp;logoColor=white" alt="Written in SwiftUI">
  <img src="https://img.shields.io/badge/languages-51-EDC66A" alt="51 languages">
  <img src="https://img.shields.io/badge/tracking-none-E08A55" alt="No tracking">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/dudo50/pourless?color=A7432F" alt="MIT license"></a>
  <a href="https://github.com/dudo50/pourless/stargazers"><img src="https://img.shields.io/github/stars/dudo50/pourless?style=social" alt="GitHub stars"></a>
</p>

<p align="center">
  No account · No ads · No cloud · No analytics · Free and open source
</p>

<p align="center">
  <b>Coming soon to the App Store.</b> Until then, you can <a href="#build-and-run">build it from source</a> in a few minutes.
</p>

<p align="center">
  <img src="docs/screenshots/today.png" width="200" alt="Today screen: log a dry day or count drinks">
  <img src="docs/screenshots/cal.png" width="200" alt="Calendar: every day as a coloured dot">
  <img src="docs/screenshots/insights.png" width="200" alt="Insights: dry-day rate, weekly average and weekday pattern">
  <img src="docs/screenshots/share.png" width="200" alt="Share image: a month of dry days as a picture">
</p>

Pourless is a free, open-source **alcohol tracker** for people who want to drink less, take a break or stay sober, without handing their data to anyone. It's a **sober day counter**, a **drink diary** and a **habit calendar** in one, and it works completely offline.

If Pourless is useful to you, a ⭐ on GitHub helps other people find it.

## Contents

- [Features](#features)
- [Works on every iPhone](#works-on-every-iphone)
- [Languages](#languages)
- [Privacy](#privacy)
- [Build and run](#build-and-run)
- [Contributing](#contributing)

## Features

- **One-tap logging.** Mark today as a dry day, or count beer, wine, spirits, cocktails and other drinks with simple steppers. Add a note if you like.
- **Log your way.** Count drink types, or only how many drinks you had. Turn the note field off if you don't use it. The welcome screen asks, and Settings can change it later.
- **Quick tally.** Tap +1 for a drink type while you're out, straight from the Today screen. If you only count, it's a single **Add a drink** button.
- **Live tally.** A count of the day's drinks with − and + buttons, so you can add a drink without opening the app. Turn it on in Settings under **Live tally**.
  - On iOS 26 and later it pops up with your daily reminder: it opens in the Dynamic Island, then stays on the Lock Screen. It isn't there before the reminder, and the Dynamic Island stays empty once the pop-up closes. Press and hold the island to open the tally again. The ✕ on the Lock Screen closes it for the day.
  - On iPhones without a Dynamic Island (iPhone SE, iPhone 11 to 13, iPhone 14 and 14 Plus, iPhone 16e and 17e), the pop-up appears at the top of the screen and then stays on the Lock Screen. Settings describes it that way on those models.
  - On iOS 18 to 25, where apps can't schedule a Live Activity, it stays on the Lock Screen while it's switched on.
  - It also shows in the Smart Stack of a paired Apple Watch (watchOS 11).
- **Colour calendar.** Every day becomes a dot coloured by how much you drank. Switch between month and year view, and swipe between months.
- **Your own scale.** You decide how many drinks count as light, moderate or heavy. Pick from three palettes: Grove, Dusk and Ember.
- **Streaks and milestones.** See your current dry streak, your best streak and a ring that counts down to the next milestone.
- **Insights.** Dry-day rate, total drinks, weekly average, average on drinking days, your biggest day, the mix of light, moderate and heavy days, a weekday pattern and a per-drink-type breakdown. View 7 days, 30 days, 12 months or all time.
- **Goals.** Set an optional weekly drink limit and a dry-days-per-week target.
- **Share as image.** Tap **Share image** under the calendar to render a month or a whole year as a picture, in light or dark style, then share it or save it to Photos. The image is made on the device.
- **Daily reminder.** A local notification at a time you choose. It can skip days you've already logged. Long-press the reminder to log a dry day without opening the app.
- **Home Screen quick actions.** Long-press the app icon to log a dry day, add a drink, or open today's entry.
- **Backups you control.** Export and import your journal as a JSON file. You also choose whether it's included in iPhone backups (off by default).
- Dark mode, Dynamic Type for body text, right-to-left layouts and VoiceOver labels on calendar days.

## Works on every iPhone

Pourless adapts its layout to the screen it runs on. It has been run in the Simulator on iPhone SE (3rd generation), iPhone 13 mini and iPhone Duo with iOS 27.2.

| Screen | Layout |
| --- | --- |
| iPhone SE, mini and other 375-point phones | One column. Long weekday names and streak counts shrink instead of wrapping. |
| Standard and Pro Max iPhones in portrait | One column. |
| **iPhone Duo unfolded** and Pro Max in landscape | Two columns on Today, Calendar and Insights; six months per row in the year view; Settings and sheets centred at a readable width. |
| iPhone Duo folded | One column on the outer display. |

The app supports portrait and landscape, so it fills the Duo's inner display instead of being shown in a box.

## Languages

All text is translated into **51 languages**, covering every system language in iOS 26 and later (regional English variants and US Spanish use the English and Spanish text):

Arabic, Bangla, Bulgarian, Catalan, Chinese (Simplified), Chinese (Traditional), Chinese (Hong Kong), Croatian, Czech, Danish, Dutch, English, Finnish, French, French (Canada), German, Greek, Gujarati, Hebrew, Hindi, Hungarian, Indonesian, Italian, Japanese, Kannada, Kazakh, Korean, Lithuanian, Malay, Malayalam, Marathi, Norwegian Bokmål, Odia, Polish, Portuguese (Brazil), Portuguese (Portugal), Punjabi, Romanian, Russian, Slovak, Slovenian, Spanish, Spanish (Latin America), Swedish, Tamil, Telugu, Thai, Turkish, Ukrainian, Urdu and Vietnamese.

Arabic, Hebrew and Urdu use right-to-left layouts. Many translations haven't been checked by a native speaker yet. If you spot something awkward in your language, please [open a translation issue](https://github.com/dudo50/pourless/issues/new?template=translation.yml) or send a pull request.

## Privacy

Pourless never connects to the internet. Your journal is a single JSON file in the app's private storage on your iPhone.

- No account, server, analytics, tracking or ads.
- No third-party SDKs or package dependencies.
- Reminders are local notifications scheduled on the device.
- The live tally is scheduled and updated by the app on the device. It uses no push notifications.
- Recap images are rendered on the device. They leave it only if you share them.
- The journal is excluded from iCloud and computer backups unless you switch that on in Settings.

See [PRIVACY.md](PRIVACY.md).

## Requirements

- iOS 18 or later
- Xcode 26 or later to build (the live tally's reminder pop-up needs the iOS 26 SDK)

## Build and run

1. Clone the repository and open `Pourless.xcodeproj`.
2. Select the **Pourless** target, then under **Signing & Capabilities** choose your team. A free Apple ID works for running on your own iPhone.
3. If Xcode reports that the bundle identifier is taken, change `io.github.dudo50.pourless` to something unique.
4. Pick a simulator or your iPhone and press **Run**.

From the command line:

```bash
xcodebuild -project Pourless.xcodeproj -scheme Pourless \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

### Debug launch arguments

Debug builds accept a few launch arguments, which are handy for screenshots and testing. Add them under *Scheme → Run → Arguments*, or pass them to `xcrun simctl launch`.

| Argument | Effect |
| --- | --- |
| `-demo` | Fills an empty journal with 200 days of sample data and skips the welcome screen |
| `-tab calendar` / `insights` / `settings` | Opens that tab |
| `-year` | Opens the calendar in year view |
| `-open 2026-12-09` | Opens the log sheet for a day |
| `-export` | Opens the share-image sheet |
| `-reminder-in 2` | Turns on the daily reminder and sets it 2 minutes from now, to try the live tally's pop-up |
| `-AppleLanguages (sk)` | Runs the app in another language (any code from the list above) |

## Project layout

```
Pourless/
  App/            App entry point, notification and quick-action handling, debug launch options
  Model/          DayKey (date math), DayEntry, LogStore (JSON file), Insights (stats), AppSettings
  Services/       ReminderScheduler (local notifications), AppRouter, QuickActions, LiveTally
  Views/          Today, Calendar, Insights, Export (recap image), Settings, shared components
  Views/Shared/Adaptive.swift   Layout widths for small phones, foldables and landscape
  Resources/      A silent sound for the live tally's pop-up, since the reminder already plays one
  Localizable.xcstrings   All UI text in 51 languages (String Catalog)
PourlessWidgets/  Widget extension that draws the live tally (Lock Screen, Dynamic Island, Apple Watch)
Shared/           Live tally attributes and button intents, used by the app and the extension
scripts/make-icon.swift   Draws the app icon with Core Graphics
```

## Contributing

Bug reports, translation fixes and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Disclaimer

Pourless is a self-tracking tool, not medical advice. If you are worried about your drinking, please talk to a doctor or a local support service.

## License

[MIT](LICENSE)
