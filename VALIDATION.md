# RegionCode 1.0.1 build 4 validation — 2026-11-10

Pinned original: huamidev/GestaltX 1.0.3, 601be665cf31a94d80480de2bdb2f2ac98829e26.

Local source check: PASS. Nine complete original files match their upstream Git blob hashes; the original manager access/release callback and region preset table match. UPSTREAM.json records the hashes. Removed RegionStore, RegionSnapshot, custom group whitelist and LiveContainer/cache adapters are absent from the app.

Original DocumentTests and test-only upstream catalog remain unchanged. Region tests use the actual RegionModel with the original GestaltFileStore and temporary fixture files. They cover the six original presets, preservation of both sales suffixes/CacheData/unrelated values, repeated no-op, original restoration including absent fields, reopening existing 1.0.1 journals, exact backup export and invalid/stale rejection. Tests inject a fixture access callback and do not exercise the iOS private APIs on macOS.

macOS tests and Release iOS build: PASS.
Run: https://github.com/ca1ebo/RegionCode/actions/runs/42744426063
Built source commit: ef1a0d0d7165e8c4e9edc52c8f29294433e37bba.

Downloaded artifact digest matches GitHub. IPA ZIP CRC, 1.0.1/build 4, unchanged Bundle ID, arm64, ad-hoc signature and Korean resources verified. Original usableAppGroups API is present. Removed custom cache/LiveContainer adapter names are absent from the executable.
IPA SHA-256: ace0972be9b85aeccafe04e5b867d933bdf83ea84e90a0aafd6460bd7f53a87e.

Non-fatal warnings: redundant try in a test assertion; original deprecated Mach-O section lookup; no AppIntents metadata; interface-orientation declaration; deprecated codesign entitlement-output syntax.

Real-device LiveContainer execution, iOS 27.0 private-API access, shutter behavior and financial-app compatibility remain unverified for this derivative build. The user reports the original GestaltX app works in LiveContainer; this is context, not a successful run of this artifact.
