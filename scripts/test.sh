#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
common=(RegionCode/GestaltDocument.swift RegionCode/DeviceCacheOptions.swift RegionCode/MobileGestaltCacheLayout.swift)
xcrun swiftc -swift-version 5 -parse-as-library "${common[@]}" tests/UpstreamCapabilities.swift tests/UpstreamDocumentTests.swift -o build/UpstreamTests
build/UpstreamTests
xcrun swiftc -swift-version 5 -parse-as-library "${common[@]}" RegionCode/RegionPreset.swift RegionCode/RegionDocument.swift RegionCode/RegionStore.swift tests/RegionTests.swift -o build/RegionTests
build/RegionTests
xcrun swiftc -swift-version 5 -parse-as-library RegionCode/AppGroupAccess.swift tests/AppGroupAccessTests.swift -o build/AppGroupAccessTests
build/AppGroupAccessTests
xcrun clang -fobjc-arc -framework Foundation RegionCode/GXEntitlementsReader.m tests/LiveContainerGroupTests.m -o build/LiveContainerGroupTests
build/LiveContainerGroupTests
