#!/bin/zsh
# Builds the submission configuration (Release, unsigned) from a commit and checks that it is safe to archive:
# production AdMob IDs, no Google sample IDs, no test devices, no QA-only code, no tracking prompt, expected names.
#
# Usage: scripts/verify_submission_build.sh <commit> <work dir>
set -euo pipefail

COMMIT=${1:?commit}
WORK=${2:?work dir}
REPO=$(cd "$(dirname "$0")/.." && pwd)
EXPECTED_APP_ID="ca-app-pub-8159885307752022~5623418140"
EXPECTED_BANNER_ID="ca-app-pub-8159885307752022/2721263497"
SAMPLE_PUBLISHER="3940256099942544"

if [[ -e "$WORK/src" ]]; then
  echo "$WORK/src already exists; use a new work dir" >&2
  exit 1
fi
mkdir -p "$WORK/src"
git -C "$REPO" archive "$COMMIT" | tar -x -C "$WORK/src"
cd "$WORK/src"

failures=0
check() {
  if eval "$2"; then
    echo "PASS  $1"
  else
    echo "FAIL  $1"
    failures=$((failures + 1))
  fi
}

check "source has no QA-only progress hold" "! grep -rq 'qaScanStartedAt\|qaRemaining' MapAlbum"
check "source has no QA bundle ID" "! grep -q 'com.kokiyamada.PicTrail.v11qa' MapAlbum.xcodeproj/project.pbxproj"
check "ads limited to general audiences (G)" "grep -q 'maxAdContentRating = GADMaxAdContentRating.general' MapAlbum/Views/ScanAdView.swift"
check "App Store icon is 1024x1024 without alpha" "[[ \"$(sips -g pixelWidth -g pixelHeight -g hasAlpha MapAlbum/Assets.xcassets/AppIcon.appiconset/*1024*.png | tail -3 | awk '{print $2}' | paste -sd' ' -)\" == '1024 1024 no' ]]"

xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release \
  -destination "generic/platform=iOS" -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO build \
  > "$WORK/build.log" 2>&1 || { echo "FAIL  build (see $WORK/build.log)"; exit 1; }

APP="$WORK/dd/Build/Products/Release-iphoneos/PicTavi.app"
plist() { /usr/libexec/PlistBuddy -c "Print $1" "$APP/Info.plist" 2>/dev/null || true; }

check "bundle ID is com.kokiyamada.PicTrail" "[[ \"$(plist CFBundleIdentifier)\" == com.kokiyamada.PicTrail ]]"
check "display name is PicTavi" "[[ \"$(plist CFBundleDisplayName)\" == PicTavi ]]"
check "executable and bundle name are PicTavi" "[[ \"$(plist CFBundleExecutable)/$(plist CFBundleName)\" == PicTavi/PicTavi ]]"
check "production AdMob app ID" "[[ \"$(plist GADApplicationIdentifier)\" == \"$EXPECTED_APP_ID\" ]]"
check "production full scan banner ID" "[[ \"$(plist PicTrailFullScanBannerAdUnitID)\" == \"$EXPECTED_BANNER_ID\" ]]"
check "no ad test devices" "[[ -z \"$(plist PicTrailAdTestDeviceIdentifiers)\" ]]"
check "no Google sample IDs in Info.plist" "! grep -aq $SAMPLE_PUBLISHER '$APP/Info.plist'"
check "no Google sample IDs in the binary" "! strings -a '$APP/PicTavi' | grep -q $SAMPLE_PUBLISHER"
check "no tracking usage description (no ATT)" "[[ -z \"$(plist NSUserTrackingUsageDescription)\" ]]"
check "app measurement delayed until the scan screen" "[[ \"$(plist GADDelayAppMeasurementInit)\" == true ]]"
check "SKAdNetwork includes Google" "plutil -p '$APP/Info.plist' | grep -q cstr6suwn9.skadnetwork"
check "privacy manifest bundled" "[[ -f '$APP/PrivacyInfo.xcprivacy' ]]"
check "Japanese and English bundled" "[[ -d '$APP/ja.lproj' && -d '$APP/en.lproj' ]]"
check "PhotosUI linked" "otool -L '$APP/PicTavi' | grep -q PhotosUI.framework"
check "consent SDK (UMP) bundled" "[[ -d '$APP/Frameworks/UserMessagingPlatform.framework' ]]"
check "export compliance declared (HTTPS only, exempt)" "[[ \"$(plist ITSAppUsesNonExemptEncryption)\" == false ]]"
check "no Debug-only launch arguments in the binary" "! strings -a '$APP/PicTavi' | grep -q 'PicTaviLaunchLocationDelay\\|PicTaviConsentGeography'"
check "compiled app icon present" "[[ -n \"$(plist CFBundleIcons:CFBundlePrimaryIcon:CFBundleIconName)\" ]]"

echo "version $(plist CFBundleShortVersionString) ($(plist CFBundleVersion)), commit $COMMIT"
if (( failures > 0 )); then
  echo "$failures check(s) failed"
  exit 1
fi
echo "all checks passed"
