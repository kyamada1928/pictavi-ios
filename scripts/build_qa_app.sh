#!/bin/zsh
# Builds the side-by-side QA app (com.kokiyamada.PicTrail.v11qa) from a commit.
#
# The QA app is the Release build with three QA-only differences:
#   - its own bundle ID, so it installs next to the TestFlight / App Store app,
#   - Google's sample AdMob IDs, so it only ever shows test ads,
#   - the full scan progress screen stays up for at least 10 seconds, so the test banner can be checked.
# None of these reach the submitted build: the commit itself is not modified.
#
# Usage: scripts/build_qa_app.sh <commit> <work dir> [device id]
#   Without a device ID it only builds. With one it also installs (overwriting the QA app only).
set -euo pipefail

COMMIT=${1:?commit}
WORK=${2:?work dir}
DEVICE=${3:-}
REPO=$(cd "$(dirname "$0")/.." && pwd)

if [[ -e "$WORK/src" ]]; then
  echo "$WORK/src already exists; use a new work dir" >&2
  exit 1
fi
mkdir -p "$WORK/src"
git -C "$REPO" archive "$COMMIT" | tar -x -C "$WORK/src"
cd "$WORK/src"

python3 -I - <<'EOF'
path = "MapAlbum/ViewModels/PhotoMapViewModel.swift"
source = open(path, encoding="utf-8").read()
start_marker = "        isFullScanInProgress = true\n"
apply_marker = """                try ensureCurrent(generation)

                applyLoadedPhotos(resolved.items, isLimited: false, loadedFromIndexCache: true)"""
assert source.count(start_marker) == 1 and source.count(apply_marker) == 1
source = source.replace(start_marker, start_marker + "        let qaScanStartedAt = Date()\n")
source = source.replace(apply_marker, """                try ensureCurrent(generation)

                let qaRemaining = 10 - Date().timeIntervalSince(qaScanStartedAt)
                if qaRemaining > 0 {
                    try await Task.sleep(nanoseconds: UInt64(qaRemaining * 1_000_000_000))
                }
                try ensureCurrent(generation)

                applyLoadedPhotos(resolved.items, isLimited: false, loadedFromIndexCache: true)""")
open(path, "w", encoding="utf-8").write(source)
EOF

# Bundle ID in the project file of the copy (a command-line override would also hit package targets).
sed -i '' 's/PRODUCT_BUNDLE_IDENTIFIER = com.kokiyamada.PicTrail;/PRODUCT_BUNDLE_IDENTIFIER = com.kokiyamada.PicTrail.v11qa;/' MapAlbum.xcodeproj/project.pbxproj
[[ $(grep -c "PRODUCT_BUNDLE_IDENTIFIER = com.kokiyamada.PicTrail.v11qa;" MapAlbum.xcodeproj/project.pbxproj) == 2 ]]

DESTINATION="generic/platform=iOS"
[[ -n "$DEVICE" ]] && DESTINATION="id=$DEVICE"

xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release \
  -destination "$DESTINATION" -derivedDataPath "$WORK/dd" -allowProvisioningUpdates \
  GAD_APPLICATION_IDENTIFIER="ca-app-pub-3940256099942544~1458002511" \
  PICTRAIL_FULL_SCAN_BANNER_AD_UNIT_ID="ca-app-pub-3940256099942544/2934735716" \
  build

APP="$WORK/dd/Build/Products/Release-iphoneos/PicTavi.app"
/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" -c "Print GADApplicationIdentifier" -c "Print PicTrailFullScanBannerAdUnitID" "$APP/Info.plist"

if [[ -n "$DEVICE" ]]; then
  xcrun devicectl device install app --device "$DEVICE" "$APP"
fi
