# 1.0.1 validation — 2026-11-10

Seven upstream core files were compared byte-for-byte against GestaltX commit 601be665cf31a94d80480de2bdb2f2ac98829e26: identical.

Original tests are copied unchanged to tests/UpstreamDocumentTests.swift, using the unchanged upstream catalog as a test-only fixture. The app has no capability catalog or feature-category screens.

Region integration tests cover all six codes, unrelated data, exact original export, reopening/restoring, originally absent codes and 1.0.0 metadata migration.

macOS test/build: PASS. GitHub Actions run https://github.com/ca1ebo/RegionCode/actions/runs/42694559590
Built source commit: 2623ae185c838565c749d89f1febb228c96c0e7a.
The unchanged upstream tests and region integration tests both passed; Release arm64 build and codesign verification passed.

Downloaded artifact SHA-256 matched GitHub's digest. IPA ZIP integrity, version 1.0.1 (build 2), unchanged Bundle ID and dedicated App Group entitlement were verified.
IPA SHA-256: 1307142c1ad497dd7717f5ade150784ad140d009a01319b10905032e30bd3747.

Non-fatal build warnings: upstream deprecated Mach-O section lookup, unused AppIntents metadata extraction, interface-orientation declaration, and deprecated codesign entitlement-output syntax.

Real-device iOS 27.0 access, SideStore re-signing, runtime App Group grant and bank-app compatibility remain unverified.
