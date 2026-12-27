#!/usr/bin/env bash
# Makes a standalone Remote Play.app out of a fresh build and the libraries of the previous release.
# usage: macos-package.sh <built chiaki binary> <previous Remote Play.app> <Sparkle.framework> <output.app> <version> <build number>
# The build number is what installed copies compare: a whole number, higher with every release.
# Then: macos-sign.sh, macos-dmg.sh, xcrun notarytool submit --wait, xcrun stapler staple.
# Needed when the build uses a library the previous release did not have: copy it in by hand first.
set -euo pipefail

binary="$1" previous="$2" sparkle="$3" app="$4" version="$5" build="$6"
root="$(cd "$(dirname "$0")/.." && pwd)"
target="$app/Contents/MacOS/chiaki"
plist="$app/Contents/Info.plist"

rm -rf "$app"
mkdir -p "$(dirname "$app")"
ditto "$previous" "$app"
rm -rf "$target" "$app/Contents/Frameworks/Sparkle.framework"
cp "$binary" "$target"
chmod u+w "$target"
ditto "$sparkle" "$app/Contents/Frameworks/Sparkle.framework"
# Only a sandboxed app needs these services
rm -rf "$app/Contents/Frameworks/Sparkle.framework/XPCServices" "$app/Contents/Frameworks/Sparkle.framework/Versions/B/XPCServices"

missing=0
while read -r library; do
	case "$library" in
		/System/*|/usr/lib/*) continue;;
		*.framework/*) relative="Frameworks/$(echo "$library" | sed -E 's#.*/([^/]+\.framework/.*)#\1#')";;
		*libSDL2*) relative="MacOS/libSDL2-2.0.0.dylib";;
		*) relative="Frameworks/$(basename "$library")";;
	esac
	[ -e "$app/Contents/$relative" ] || { echo "Not in the previous release: $library" >&2; missing=1; }
	install_name_tool -change "$library" "@executable_path/../$relative" "$target" 2>/dev/null
done < <(otool -L "$binary" | tail -n +2 | awk '{print $1}')
[ "$missing" = 0 ]
otool -l "$target" | awk '/LC_RPATH/{f=1} f&&/ path /{print $2;f=0}' | while read -r rpath; do
	install_name_tool -delete_rpath "$rpath" "$target" 2>/dev/null
done

set_key() { plutil -replace "$1" "-$2" "$3" "$plist"; }
set_key CFBundleShortVersionString string "$version"
set_key CFBundleVersion string "$build"
set_key SUFeedURL string "https://rabbitmade.com/appcast/remote-play.xml"
set_key SUPublicEDKey string "fHptJCfHkZNIaEuaO5p4Wv9A3qJVbhT6/6tprZnr0bI="
set_key SUEnableAutomaticChecks bool YES

# The binary must not depend on this Mac or tell where it was built
if otool -L "$target" | grep -E '/opt/homebrew|@rpath|/Users/'; then exit 1; fi
if LC_ALL=C grep -a -q -F -e "$HOME" -e "$root" "$target"; then
	echo "The binary holds local paths: add -ffile-prefix-map=$HOME=/src and -ffile-prefix-map=$root=/src/remote-play to the compiler flags" >&2
	exit 1
fi
