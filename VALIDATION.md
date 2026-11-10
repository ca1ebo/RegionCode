# RegionCode 1.0.1 build 4 validation — 2026-11-10

Pinned original: huamidev/GestaltX 1.0.3, 601be665cf31a94d80480de2bdb2f2ac98829e26.

Local source check: PASS. Nine complete original files match their upstream Git blob hashes; the original manager access/release callback and region preset table match. UPSTREAM.json records the hashes. Removed RegionStore, RegionSnapshot, custom group whitelist and LiveContainer/cache adapters are absent from the app.

Original DocumentTests and test-only upstream catalog remain unchanged. Region tests use the actual RegionModel with the original GestaltFileStore and temporary fixture files. They cover the six original presets, preservation of both sales suffixes/CacheData/unrelated values, repeated no-op, original restoration including absent fields, reopening existing 1.0.1 journals, exact backup export and invalid/stale rejection. Tests inject a fixture access callback and do not exercise the iOS private APIs on macOS.

macOS tests and Release iOS build: pending for build 4.

Real-device LiveContainer execution, iOS 27.0 private-API access, shutter behavior and financial-app compatibility remain unverified for this derivative build. The user reports the original GestaltX app works in LiveContainer; this is context, not a successful run of this artifact.
