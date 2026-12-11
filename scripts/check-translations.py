#!/usr/bin/env python3
"""Checks Pourless/Localizable.xcstrings: every string has every language,
and every translation keeps the source text's placeholders (%@, %lld, %d).

Run from the repository folder: python3 scripts/check-translations.py
"""
import collections
import json
import re
import sys

CATALOG = "Pourless/Localizable.xcstrings"
PLACEHOLDER = re.compile(r"%(?:\d+\$)?(@|lld|d)")


def placeholders(text):
    return collections.Counter(PLACEHOLDER.findall(text))


def values(localization):
    """Yields (form, text) for a plain string or each plural form."""
    if "stringUnit" in localization:
        yield "", localization["stringUnit"]["value"]
    for form, unit in localization.get("variations", {}).get("plural", {}).items():
        yield form, unit["stringUnit"]["value"]


def main():
    strings = json.load(open(CATALOG, encoding="utf-8"))["strings"]
    languages = sorted({lang for entry in strings.values() for lang in entry.get("localizations", {})} - {"en"})
    problems = []
    for key, entry in strings.items():
        if entry.get("shouldTranslate") is False:
            continue
        localizations = entry.get("localizations", {})
        expected = placeholders(key)
        for lang in languages:
            if lang not in localizations:
                problems.append(f"{lang}: missing {key!r}")
                continue
            for form, text in values(localizations[lang]):
                found = placeholders(text)
                # Plural "one"/"two"/"zero" forms may spell the number out.
                if form in ("one", "two", "zero") and not found:
                    continue
                if found != expected:
                    problems.append(f"{lang}{'.' + form if form else ''}: placeholders differ in {key!r}: {text!r}")
    if problems:
        print("\n".join(problems))
        print(f"\n{len(problems)} problem(s) in {CATALOG}")
        return 1
    print(f"OK: {len(strings)} strings, {len(languages) + 1} languages")
    return 0


if __name__ == "__main__":
    sys.exit(main())
