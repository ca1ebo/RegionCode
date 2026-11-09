#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
xcrun swiftc -swift-version 5 -parse-as-library \
  RegionCode/RegionDocument.swift RegionCode/RegionStore.swift tests/RegionTests.swift \
  -o build/RegionTests
build/RegionTests
