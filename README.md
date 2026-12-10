<p align="center">
  <img src="Pourless/Assets.xcassets/Logo.imageset/Logo.png" width="96" alt="Pourless icon">
</p>

<h1 align="center">Pourless</h1>

<p align="center">
  A calm, private drink calendar for iPhone.<br>
  Log a dry day in one tap, count what you had on the others, and watch your months fill with colour.
</p>

<p align="center">
  No account · No ads · No cloud · No analytics · Free and open source
</p>

<p align="center">
  <img src="docs/screenshots/today.png" width="200" alt="Today screen">
  <img src="docs/screenshots/cal.png" width="200" alt="Calendar">
  <img src="docs/screenshots/insights.png" width="200" alt="Insights">
  <img src="docs/screenshots/exportyear.png" width="200" alt="Share image">
</p>

## Features

- **One-tap logging.** Mark today as a dry day, or count beer, wine, spirits, cocktails and other drinks with simple steppers. Add a note if you like.
- **Quick tally.** Tap +1 for a drink type while you're out, straight from the Today screen.
- **Colour calendar.** Every day becomes a dot coloured by how much you drank. Switch between month and year view, and swipe between months.
- **Your own scale.** You decide how many drinks count as light, moderate or heavy. Pick from three palettes: Tide, Dusk and Ember.
- **Streaks and milestones.** See your current dry streak, your best streak and a ring that counts down to the next milestone.
- **Insights.** Dry-day rate, total drinks, weekly average, average on drinking days, your biggest day, the mix of light, moderate and heavy days, a weekday pattern and a per-drink-type breakdown. View 7 days, 30 days, 12 months or all time.
- **Goals.** Set an optional weekly drink limit and a dry-days-per-week target.
- **Share as image.** Render a month or a whole year as a picture, in light or dark style, then share it or save it to Photos. The image is made on the device.
- **Daily reminder.** A local notification at a time you choose. It can skip days you've already logged. Long-press the reminder to log a dry day without opening the app.
- **Home Screen quick actions.** Long-press the app icon to log a dry day, add a drink, or open today's entry.
- **Backups you control.** Export and import your journal as a JSON file. You also choose whether it's included in iPhone backups (off by default).
- **15 languages.** English, Chinese (Simplified), Hindi, Spanish, French, Arabic, Bengali, Portuguese, Russian, Urdu, Indonesian, German, Japanese, Marathi and Turkish. Right-to-left layouts are supported.
- Dark mode, Dynamic Type for body text and VoiceOver labels on calendar days.

## Privacy

Pourless never connects to the internet. Your journal is a single JSON file in the app's private storage on your iPhone.

- No account, server, analytics, tracking or ads.
- No third-party SDKs or package dependencies.
- Reminders are local notifications scheduled on the device.
- Recap images are rendered on the device. They leave it only if you share them.
- The journal is excluded from iCloud and computer backups unless you switch that on in Settings.

See [PRIVACY.md](PRIVACY.md).

## Requirements

- iOS 17 or later (iPhone)
- Xcode 16 or later to build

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

## Project layout

```
Pourless/
  App/            App entry point, notification and quick-action handling, debug launch options
  Model/          DayKey (date math), DayEntry, LogStore (JSON file), Insights (stats), AppSettings
  Services/       ReminderScheduler (local notifications), AppRouter, QuickActions
  Views/          Today, Calendar, Insights, Export (recap image), Settings, shared components
  Localizable.xcstrings   All UI text in 15 languages (String Catalog)
scripts/make-icon.swift   Draws the app icon with Core Graphics
```

## Translations

All text lives in `Pourless/Localizable.xcstrings`. Open it in Xcode to edit translations or add a language. Fixes from native speakers are very welcome. Please open a pull request.

## Disclaimer

Pourless is a self-tracking tool, not medical advice. If you are worried about your drinking, please talk to a doctor or a local support service.

## License

[MIT](LICENSE)
