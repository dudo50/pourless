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
- **Log your way.** Count drink types, or only how many drinks you had. Turn the note field off if you don't use it. The welcome screen asks, and Settings can change it later.
- **Quick tally.** Tap +1 for a drink type while you're out, straight from the Today screen. If you only count, it's a single **Add a drink** button.
- **Live tally.** A count of the day's drinks with − and + buttons, so you can add a drink without opening the app. Turn it on in Settings under **Live tally**.
  - On iOS 26 and later it pops up with your daily reminder: it opens in the Dynamic Island, then stays on the Lock Screen. It isn't there before the reminder, and the Dynamic Island stays empty once the pop-up closes. Press and hold the island to open the tally again. The ✕ on the Lock Screen closes it for the day.
  - On iOS 18 to 25, where apps can't schedule a Live Activity, it stays on the Lock Screen while it's switched on.
  - It also shows in the Smart Stack of a paired Apple Watch (watchOS 11). iPhones without a Dynamic Island show it on the Lock Screen and in Notification Center.
- **Colour calendar.** Every day becomes a dot coloured by how much you drank. Switch between month and year view, and swipe between months.
- **Your own scale.** You decide how many drinks count as light, moderate or heavy. Pick from three palettes: Grove, Dusk and Ember.
- **Streaks and milestones.** See your current dry streak, your best streak and a ring that counts down to the next milestone.
- **Insights.** Dry-day rate, total drinks, weekly average, average on drinking days, your biggest day, the mix of light, moderate and heavy days, a weekday pattern and a per-drink-type breakdown. View 7 days, 30 days, 12 months or all time.
- **Goals.** Set an optional weekly drink limit and a dry-days-per-week target.
- **Share as image.** Tap **Share image** under the calendar to render a month or a whole year as a picture, in light or dark style, then share it or save it to Photos. The image is made on the device.
- **Daily reminder.** A local notification at a time you choose. It can skip days you've already logged. Long-press the reminder to log a dry day without opening the app. On iOS 26 and later the live tally can pop up with it.
- **Home Screen quick actions.** Long-press the app icon to log a dry day, add a drink, or open today's entry.
- **Backups you control.** Export and import your journal as a JSON file. You also choose whether it's included in iPhone backups (off by default).
- **15 languages.** English, Chinese (Simplified), Hindi, Spanish, French, Arabic, Bengali, Portuguese, Russian, Urdu, Indonesian, German, Japanese, Marathi and Turkish. Right-to-left layouts are supported.
- Dark mode, Dynamic Type for body text and VoiceOver labels on calendar days.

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

- iOS 18 or later (iPhone XS and newer)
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

## Project layout

```
Pourless/
  App/            App entry point, notification and quick-action handling, debug launch options
  Model/          DayKey (date math), DayEntry, LogStore (JSON file), Insights (stats), AppSettings
  Services/       ReminderScheduler (local notifications), AppRouter, QuickActions, LiveTally
  Views/          Today, Calendar, Insights, Export (recap image), Settings, shared components
  Resources/      A silent sound for the live tally's pop-up, since the reminder already plays one
  Localizable.xcstrings   All UI text in 15 languages (String Catalog)
PourlessWidgets/  Widget extension that draws the live tally (Lock Screen, Dynamic Island, Apple Watch)
Shared/           Live tally attributes and button intents, used by the app and the extension
scripts/make-icon.swift   Draws the app icon with Core Graphics
```

## Translations

All text lives in `Pourless/Localizable.xcstrings`. Open it in Xcode to edit translations or add a language. Fixes from native speakers are very welcome. Please open a pull request.

## Disclaimer

Pourless is a self-tracking tool, not medical advice. If you are worried about your drinking, please talk to a doctor or a local support service.

## License

[MIT](LICENSE)
