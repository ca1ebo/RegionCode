#!/bin/bash
# Ad-hoc signing preserves the entitlement request for SideStore to re-sign.
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/test.sh
xcodebuild -project RegionCode.xcodeproj -scheme RegionCode -configuration Release \
  -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY='' build

staging=$(mktemp -d "${TMPDIR:-/tmp}/regioncode.XXXXXX")
trap 'rm -rf "$staging"' EXIT
mkdir -p "$staging/Payload"
ditto build/DerivedData/Build/Products/Release-iphoneos/RegionCode.app "$staging/Payload/RegionCode.app"
app="$staging/Payload/RegionCode.app"
python3 - "$app/Info.plist" "$staging/entitlements.plist" <<'PY'
import plistlib, sys
with open(sys.argv[1], 'rb') as source:
    info = plistlib.load(source)
group = info['RegionCodeAppGroup']
assert group == 'group.' + info['CFBundleIdentifier']
assert '$(' not in group, 'App Group build setting was not expanded'
with open(sys.argv[2], 'wb') as target:
    plistlib.dump({'com.apple.security.application-groups': [group]}, target)
PY
codesign --force --sign - --entitlements "$staging/entitlements.plist" "$app"
codesign --verify --strict "$app"
codesign -d --entitlements :- "$app" > "$staging/signed-entitlements.plist"
python3 - "$staging/entitlements.plist" "$staging/signed-entitlements.plist" <<'PY'
import plistlib, sys
with open(sys.argv[1], 'rb') as source:
    requested = plistlib.load(source)
with open(sys.argv[2], 'rb') as source:
    signed = plistlib.load(source)
assert signed['com.apple.security.application-groups'] == requested['com.apple.security.application-groups']
PY
ditto -c -k --keepParent "$staging/Payload" build/RegionCode-1.0.1-LiveContainer.ipa
echo 'Created build/RegionCode-1.0.1-LiveContainer.ipa (SideStore must re-sign before installation).'
