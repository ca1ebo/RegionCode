#!/bin/bash
# Ad-hoc package for import into LiveContainer; standalone installation requires re-signing.
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/test.sh
python3 scripts/generate_localization.py
xcodebuild -project GestaltX.xcodeproj -scheme GestaltX -configuration Release \
  -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY='' build

staging=$(mktemp -d "${TMPDIR:-/tmp}/regioncode.XXXXXX")
trap 'rm -rf "$staging"' EXIT
mkdir -p "$staging/Payload"
ditto build/DerivedData/Build/Products/Release-iphoneos/RegionCode.app "$staging/Payload/RegionCode.app"
app="$staging/Payload/RegionCode.app"
python3 - "$app/Info.plist" GestaltX/GestaltX.entitlements "$staging/entitlements.plist" <<'PY'
import plistlib, sys
with open(sys.argv[1], 'rb') as source:
    info = plistlib.load(source)
with open(sys.argv[2], 'rb') as source:
    entitlements = plistlib.load(source)
groups = [group.replace('$(PRODUCT_BUNDLE_IDENTIFIER)', info['CFBundleIdentifier'])
          for group in entitlements['com.apple.security.application-groups']]
assert all(group.startswith('group.') and '$(' not in group for group in groups)
entitlements['com.apple.security.application-groups'] = groups
with open(sys.argv[3], 'wb') as target:
    plistlib.dump(entitlements, target)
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
ditto -c -k --keepParent "$staging/Payload" build/RegionCode-1.0.1-build7.ipa
echo 'Created build/RegionCode-1.0.1-build7.ipa for import into LiveContainer.'
