#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
python3 scripts/check-upstream.py
common=(RegionCode/GestaltDocument.swift RegionCode/DeviceCacheOptions.swift RegionCode/MobileGestaltCacheLayout.swift)
xcrun swiftc -swift-version 5 -parse-as-library "${common[@]}" tests/UpstreamCapabilities.swift tests/UpstreamDocumentTests.swift -o build/UpstreamTests
build/UpstreamTests
xcrun clang -fobjc-arc -c RegionCode/GXEntitlementsReader.m -o build/GXEntitlementsReader.o
xcrun clang -fobjc-arc -c RegionCode/worse_query.m -o build/worse_query.o
xcrun swiftc -swift-version 5 -parse-as-library -import-objc-header RegionCode/RegionCode-Bridging-Header.h \
  "${common[@]}" RegionCode/RegionPreset.swift RegionCode/RegionModel.swift tests/RegionTests.swift \
  build/GXEntitlementsReader.o build/worse_query.o -framework Foundation -o build/RegionTests
build/RegionTests
