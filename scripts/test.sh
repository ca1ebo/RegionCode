#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
python3 scripts/check-upstream.py
common=(GestaltX/GestaltDocument.swift GestaltX/DeviceCacheOptions.swift GestaltX/MobileGestaltCacheLayout.swift GestaltX/Capabilities.swift)
for suite in DocumentTests BackupIntegrityTests BackupLayoutTests ArtworkPreservationTests IntegerValueTests FieldValuePrecisionTests RegionScopeTests; do
  sources=("${common[@]}" "tests/$suite.swift")
  if [[ "$suite" == DocumentTests ]]; then sources+=(tests/WAPITests.swift); fi
  xcrun swiftc -swift-version 5 -parse-as-library "${sources[@]}" -o "build/$suite"
  "build/$suite"
done
for suite in SharedPlistInboxTests SharedImportQueueTests DevicePlistIdentityTests DeviceBoundPlistTests CoordinatedPlistReadTests; do
  xcrun swiftc -swift-version 5 -parse-as-library "${common[@]}" Shared/SharedPlistInbox.swift GestaltX/SharedImportQueue.swift \
    GestaltX/DevicePlistIdentity.swift GestaltX/DeviceBoundPlist.swift "tests/$suite.swift" -o "build/$suite"
  "build/$suite"
done
