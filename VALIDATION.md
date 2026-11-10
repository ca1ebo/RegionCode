# RegionCode 1.0.1 build 5 validation — 2026-11-10

Pinned original: huamidev/GestaltX 1.0.3, 601be665cf31a94d80480de2bdb2f2ac98829e26.

Source check: PASS. Nine original files, the original manager access/release callback and region preset table remain unchanged. UPSTREAM.json records their source hashes. Removed custom access/group/cache adapters remain absent.

The region-only UI restores upstream startup/selection behavior: one automatic initial read, a silent initial access error followed by explicit-error manual retry, a Keep Current default, all original preset options, and reset to Keep Current after reading or committing. Native access/storage implementations are unchanged.

Tests run the unchanged upstream DocumentTests and the actual RegionModel with temporary files through the original GestaltFileStore. New coverage includes startup once, no duplicate reads or discarded staged choice on repeated appearance, already-loaded document preservation, manual reread, silent initial failure/manual retry, Keep Current with KH and absent keys, no region writes for Keep Current, and reset after apply/restore. Existing coverage retains all six regions, both sales suffixes/CacheData/unrelated values, durable journal reopening, original restore, backup export and stale/invalid rejection.

macOS tests and Release iOS build: PASS.
Run: https://github.com/ca1ebo/RegionCode/actions/runs/42755744231
Built source commit: b35e8fefe4184b0ebd18514e6000503cba50c6b1.

Downloaded artifact SHA-256 matches GitHub. IPA CRC, version 1.0.1/build 5, unchanged Bundle ID, arm64, ad-hoc entitlement signature, original group API and compiled Korean Keep Current string verified. Removed custom access adapters remain absent from the binary.
IPA SHA-256: fef44a1c9724a70bbd01647c3172bb19d2b22d6316a00787eb2ca833e2f2e59e.

Non-fatal warnings are unchanged upstream Mach-O lookup deprecation, no AppIntents metadata, interface-orientation declaration and codesign entitlement-output syntax deprecation.

The user reports successful device reading with the prior build in LiveContainer and supplied a screenshot showing KH. This is not device verification of build 5's lifecycle/selection changes. Real-device startup UI, region-write/restart effects and financial-app compatibility remain unverified for this build. macOS tests inject a fixture access callback and do not execute the iOS private APIs.
