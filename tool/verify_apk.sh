#!/bin/sh
# Checks a release APK before publishing it: signed with the official key and
# without internet permission. Usage: tool/verify_apk.sh <apk>...
set -eu

# SHA-256 of the release certificate, also in SECURITY.md. An APK signed with
# another key could not be installed over the ones already published.
certificate=f387758aa1d91f93caddb59a9823e7862aba8bb18c8dc12eac727db16218b847

sdk=${ANDROID_HOME:-$HOME/Library/Android/sdk}
tools=$(find "$sdk/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -n 1)

for apk in "$@"; do
  if ! "$tools/apksigner" verify --print-certs "$apk" | grep -q "SHA-256 digest: $certificate"; then
    echo "✖ $apk is not signed with the release key" >&2
    exit 1
  fi
  permissions=$("$tools/aapt2" dump permissions "$apk")
  if echo "$permissions" | grep -q 'android.permission.INTERNET'; then
    echo "✖ $apk asks for the internet permission" >&2
    exit 1
  fi
  echo "✓ $apk"
done
