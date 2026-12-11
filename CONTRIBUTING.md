# Contributing to Pourless

Thanks for helping. Pourless is small on purpose, so the best contributions keep it calm, private and simple.

## Ways to help

- **Fix a translation.** All text lives in `Pourless/Localizable.xcstrings` (51 languages). Many were written without a native speaker's review. Open the file in Xcode, find your language, and correct anything that reads awkwardly. A pull request is ideal; a [translation issue](https://github.com/dudo50/pourless/issues/new?template=translation.yml) with the better wording is fine too.
- **Report a bug.** Use the [bug report form](https://github.com/dudo50/pourless/issues/new?template=bug_report.yml) and include your iPhone model and iOS version. Layouts differ a lot between an iPhone SE, a Pro Max and an unfolded iPhone Duo.
- **Suggest a feature.** Use the [feature request form](https://github.com/dudo50/pourless/issues/new?template=feature_request.yml). Ideas that need an account, a server or analytics won't fit the app.
- **Star the repo.** It helps other people find a private alcohol tracker.

## Ground rules

- No network code, analytics, ads or third-party SDKs. The privacy promise in [PRIVACY.md](PRIVACY.md) has to stay true.
- No package dependencies. Everything is SwiftUI and Apple frameworks.
- Supportive, non-judgemental wording. Pourless is for people drinking less, taking a break or staying sober.

## Development

1. Open `Pourless.xcodeproj` in Xcode 26 or later.
2. Add `-demo` under *Scheme → Run → Arguments* to fill the app with sample data.
3. Check your change on a small phone (iPhone SE (3rd generation)) and a wide screen (iPhone Duo unfolded, or a Pro Max in landscape). `Pourless/Views/Shared/Adaptive.swift` holds the layout widths.
4. Try at least one right-to-left language with `-AppleLanguages (ar)` and one long one with `-AppleLanguages (ml)`.

New UI text must be added to `Localizable.xcstrings` with a translation for every language. If you can't translate, leave the language out and say so in the pull request; someone else can fill it in.

## Pull requests

- Keep each pull request to one change.
- Describe what you tested and on which devices.
- The **Build** workflow must pass.
