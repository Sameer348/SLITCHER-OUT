#!/bin/bash
# Installs the simulator build and seeds demo progress for store screenshots.
# Usage: tool/seed_sim.sh <device-udid> <first-uncompleted-level>
D=$1; FIRST=${2:-45}
xcrun simctl terminate $D com.yourcompany.slitherout 2>/dev/null
xcrun simctl install $D build/ios/iphonesimulator/Runner.app
DATA=$(xcrun simctl get_app_container $D com.yourcompany.slitherout data)
mkdir -p "$DATA/Library/Preferences"
python3 - "$DATA/Library/Preferences/com.yourcompany.slitherout.plist" "$FIRST" <<'PY'
import json, plistlib, sys
first = int(sys.argv[2])
stars = {str(i): [3, 3, 2, 3, 1, 3, 2][i % 7] for i in range(1, 45) if i != first}
plistlib.dump({'flutter.progress.stars': json.dumps(stars), 'flutter.progress.unlocked': 45},
              open(sys.argv[1], 'wb'), fmt=plistlib.FMT_BINARY)
PY
xcrun simctl spawn $D killall cfprefsd 2>/dev/null
xcrun simctl launch $D com.yourcompany.slitherout >/dev/null
