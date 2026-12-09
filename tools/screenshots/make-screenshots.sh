#!/usr/bin/env bash
# Runs the screenshot UI test on an iPhone Pro Max simulator and writes build/screenshots/01-today.png to 07-paywall.png.
# There is no 06: the lock screen widget shot is taken by hand on a phone.
set -euo pipefail

cd "$(dirname "$0")/../.."
fail() { echo "make screenshots: $*" >&2; exit 1; }

uuid_re='[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}'

# The highest-numbered iPhone Pro Max that is installed, or a new one from the newest device type.
sim_id=$(xcrun simctl list devices available | grep -E 'iPhone .*Pro Max' | sort -V | tail -1 | grep -oE "$uuid_re" || true)
if [ -z "$sim_id" ]; then
  device_type=$(xcrun simctl list devicetypes | grep -E 'iPhone .*Pro Max' | sort -V | tail -1 | grep -oE 'com\.apple\.CoreSimulator\.SimDeviceType\.[A-Za-z0-9-]+' || true)
  [ -n "$device_type" ] || fail "no iPhone Pro Max device type is installed"
  sim_id=$(xcrun simctl create "Nichiji Screenshots" "$device_type")
fi
echo "Simulator: $sim_id"

xcrun simctl boot "$sim_id" 2>/dev/null || true
xcrun simctl bootstatus "$sim_id" -b
xcrun simctl status_bar "$sim_id" override --time 9:41 --batteryState charged --batteryLevel 100 \
  --cellularMode active --cellularBars 4 --wifiBars 3

xcodegen generate
rm -rf build/screenshots.xcresult build/screenshots-raw build/screenshots
xcodebuild test -project Nichiji.xcodeproj -scheme NichijiScreenshots -destination "id=$sim_id" \
  -resultBundlePath build/screenshots.xcresult
xcrun xcresulttool export attachments --path build/screenshots.xcresult --output-path build/screenshots-raw

mkdir -p build/screenshots
python3 -I - <<'PY'
import json, shutil, sys
from pathlib import Path

raw = Path("build/screenshots-raw")
out = Path("build/screenshots")
manifest = json.loads((raw / "manifest.json").read_text())

def attachments(node):
    """Every attachment record in the manifest, whatever the nesting."""
    if isinstance(node, dict):
        if "exportedFileName" in node:
            yield node
        else:
            for value in node.values():
                yield from attachments(value)
    elif isinstance(node, list):
        for item in node:
            yield from attachments(item)

seen = set()
for attachment in attachments(manifest):
    stem = attachment.get("suggestedHumanReadableName", "").split("_")[0]
    if stem[:2].isdigit() and stem[2:3] == "-" and stem not in seen:
        shutil.copy(raw / attachment["exportedFileName"], out / (stem + ".png"))
        seen.add(stem)
count = len(seen)
if count == 0:
    sys.exit("make screenshots: no screenshot attachments found in manifest.json")
PY

pngs=$(find build/screenshots -name '*.png' | wc -l | tr -d ' ')
[ "$pngs" = "6" ] || fail "expected 6 screenshots, found $pngs"
for file in build/screenshots/*.png; do
  size=$(sips -g pixelWidth -g pixelHeight "$file" | awk '/pixelWidth/ {w=$2} /pixelHeight/ {h=$2} END {print w "x" h}')
  [ "$size" = "1320x2868" ] || fail "$file is $size, expected 1320x2868"
done
echo "Wrote 6 screenshots to build/screenshots"
