#!/usr/bin/env bash
# Sets the repository's description, website, topics and GitHub Pages site,
# which GitHub search and Google use to rank and describe the project.
# Run once from the repository folder, signed in with `gh auth login`.
set -euo pipefail

REPO="dudo50/pourless"
SITE="https://dudo50.github.io/pourless/"

gh repo edit "$REPO" \
  --description "Private alcohol tracker & dry-day calendar for iPhone. Log dry days in one tap, count drinks, see streaks. Offline, no account, no ads. SwiftUI, 51 languages." \
  --homepage "$SITE" \
  --enable-issues \
  --enable-discussions

# GitHub allows at most 20 topics.
gh repo edit "$REPO" \
  --add-topic ios \
  --add-topic iphone \
  --add-topic swift \
  --add-topic swiftui \
  --add-topic ios-app \
  --add-topic alcohol-tracker \
  --add-topic drink-tracker \
  --add-topic sobriety \
  --add-topic sober \
  --add-topic quit-drinking \
  --add-topic habit-tracker \
  --add-topic health \
  --add-topic privacy \
  --add-topic offline-first \
  --add-topic no-tracking \
  --add-topic live-activities \
  --add-topic dynamic-island \
  --add-topic widgetkit \
  --add-topic localization \
  --add-topic open-source

# Serve docs/ as the project website (docs/index.html). Ignore the error if Pages is already on.
gh api --method POST "repos/$REPO/pages" \
  -f "source[branch]=main" -f "source[path]=/docs" >/dev/null 2>&1 \
  || gh api --method PUT "repos/$REPO/pages" \
       -f "source[branch]=main" -f "source[path]=/docs" >/dev/null

echo "Done. Last step by hand: Settings → General → Social preview → upload docs/social-preview.png"
