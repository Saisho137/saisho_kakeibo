#!/bin/sh
# Prints the release notes of the version in pubspec.yaml: its section of
# CHANGELOG.md plus the installation steps. Fails if there is no section.
set -eu
cd "$(dirname "$0")/.."

version=$(sed -n 's/^version: \([^+]*\).*/\1/p' pubspec.yaml)
notes=$(awk -v title="## $version" '$0 == title { on = 1; next } /^## / { on = 0 } on' CHANGELOG.md)

if [ -z "$(printf '%s' "$notes" | tr -d '[:space:]')" ]; then
  echo "CHANGELOG.md has no section \"## $version\"" >&2
  exit 1
fi

printf '%s\n' "$notes" | sed '/./,$!d'
sed "s/@VERSION@/$version/g" .github/release-footer.md
