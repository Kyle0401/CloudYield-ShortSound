#!/bin/bash
set -eu
cd "$(dirname "$0")"
swift build -c release
mkdir -p dist
tmp="$(mktemp -d dist/build.XXXXXX)"
trap 'rm -rf "$tmp"' EXIT
app="$tmp/CloudYield.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp .build/release/CloudYield "$app/Contents/MacOS/CloudYield"
# Omit local debug paths from the distributable binary before signing.
xcrun strip -S "$app/Contents/MacOS/CloudYield"
cp Sources/Resources/Info.plist "$app/Contents/Info.plist"
for field in CFBundleName CFBundleExecutable; do
  plutil -replace "$field" -string CloudYield "$app/Contents/Info.plist"
done
plutil -replace CFBundleIdentifier -string com.lhish.cloudyield "$app/Contents/Info.plist"
plutil -replace CFBundleVersion -string 7 "$app/Contents/Info.plist"
cp LICENSE "$app/Contents/Resources/LICENSE"
codesign --force --sign - --options runtime --entitlements Entitlements.plist "$app"
codesign --verify --deep --strict "$app"
if LC_ALL=C grep -aq '/Users/' "$app/Contents/MacOS/CloudYield"; then
    echo 'The executable contains a local home path. Aborting packaging.' >&2
    exit 1
fi
if [ -e dist/CloudYield.app ]; then
    mv dist/CloudYield.app "$tmp/previous.app"
fi
mv "$app" dist/CloudYield.app
