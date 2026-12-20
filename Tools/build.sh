#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
sdk="${DROPPYKIT_ROOT:-$HOME/.local/share/droppykit/v1.35.0}"
if [[ ! -d "$sdk/Sources/DroppyKit" || ! -x "$sdk/Scripts/validate-droplet.sh" ]]; then
    echo "Missing DroppyKit v1.35.0 at $sdk. Set DROPPYKIT_ROOT (see README)." >&2
    exit 1
fi
frameworks=""
for app in /Applications/Droppy.app "$HOME/Applications/Droppy.app"; do
    if [[ -f "$app/Contents/Frameworks/DroppyKit.framework/DroppyKit" ]]; then
        frameworks="$app/Contents/Frameworks"
        echo "Using DroppyKit from $app"
        break
    fi
done
if [[ -z "$frameworks" ]]; then
    echo "DroppyKit.framework missing. Install Droppy 17 or later in /Applications or ~/Applications." >&2
    exit 1
fi
mkdir -p .build
work=$(mktemp -d .build/middle-tap.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
swiftc -swift-version 6 Sources/MiddleTap/Tap.swift Tests/main.swift -o "$work/test"
"$work/test"
python3 Tools/module.py "$sdk" "$work/local"
bundle="$work/MiddleTap.droplet"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources"
swiftc -swift-version 6 -O -enable-library-evolution -emit-library -module-name MiddleTap -I "$work/local" -F "$frameworks" -framework DroppyKit -Xlinker -install_name -Xlinker @rpath/MiddleTap -Xlinker -rpath -Xlinker @executable_path/../Frameworks Sources/MiddleTap/*.swift -o "$bundle/Contents/MacOS/MiddleTap"
cp droplet.json "$bundle/Contents/Resources/"
cp -R Assets .droppykit/MiddleTap.icon "$bundle/Contents/Resources/"
python3 - "$bundle" <<'PY'
import json, plistlib, sys
d=json.load(open('droplet.json'))
p=dict(CFBundleDevelopmentRegion='en',CFBundleExecutable='MiddleTap',CFBundleIdentifier='app.getdroppy.droplet.middle-tap',CFBundleInfoDictionaryVersion='6.0',CFBundleName='MiddleTap',CFBundlePackageType='BNDL',CFBundleShortVersionString=d['version'],CFBundleVersion=d['version'],NSPrincipalClass='MiddleTapPrincipal',DroppyDropletID=d['id'],DroppyKitABI=d['kit']['abi'],DroppyKitMinAPI=d['kit']['minAPI'],DroppyMinAppVersion=d['minAppVersion'],DroppyPermissions=d['capabilities'])
plistlib.dump(p,open(sys.argv[1] + '/Contents/Info.plist','wb'))
PY
codesign -f -s - "$bundle"
codesign --verify --strict "$bundle"
"$sdk/Scripts/validate-droplet.sh" --bundle "$bundle" --linkage-only
swiftc -swift-version 6 -I "$work/local" -F "$frameworks" -framework DroppyKit -Xlinker -rpath -Xlinker "$frameworks" Tools/Smoke.swift -o "$work/smoke"
"$work/smoke" "$bundle"
rm -rf .build/MiddleTap.droplet
mv "$bundle" .build/
echo "Built .build/MiddleTap.droplet"
