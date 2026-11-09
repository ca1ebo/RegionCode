# 1.0.1 validation — 2026-11-10

Seven upstream core files were compared byte-for-byte against GestaltX commit 601be665cf31a94d80480de2bdb2f2ac98829e26: identical.

Original tests are copied unchanged to tests/UpstreamDocumentTests.swift, using the unchanged upstream catalog as a test-only fixture. The app has no capability catalog or feature-category screens.

Region integration tests cover all six codes, unrelated data, exact original export, reopening/restoring, originally absent codes and 1.0.0 metadata migration.

macOS test/build results: pending for 1.0.1. Prior 1.0.0 results do not validate this version.

Real-device iOS 27.0 access, SideStore re-signing, runtime App Group grant and bank-app compatibility remain unverified.
