# 1.0.1 LiveContainer build 3 validation — 2026-11-10

Seven upstream core files remain byte-identical to GestaltX commit 601be665cf31a94d80480de2bdb2f2ac98829e26. Original document tests remain unchanged.

New checks cover host-cache preservation on success, negative handles and exceptions; token release when restoration fails; retained cache recovery after interruption; preserving concurrent writes; rejecting foreign symlinks; and locking simultaneous RegionCode accesses. Native tests cover LiveContainer host-group discovery in classic/multitasking modes and invalid host responses.

macOS test/build: PASS. Original document tests, region integration/migration tests, host-cache tests and native host-group tests all passed. Release arm64 build and codesign verification passed.

Run: https://github.com/ca1ebo/RegionCode/actions/runs/42742652724
Built source: 9d315afbcd0d710f3c704eb37c0364e11b83cd63.

Downloaded artifact SHA-256 matches GitHub. IPA CRC, version 1.0.1/build 3, unchanged Bundle ID, arm64, host API references and ad-hoc App Group entitlements verified.
IPA SHA-256: e0e795382740f1175b80595a98c149aa8c884975935a639b6b5de3dd0980e72a.

LiveContainer on-device execution, host signing/entitlement discovery, real private-API access and region changes on iOS 27.0 remain unverified. Other LiveContainer processes do not honor our lock and must be closed before use. During the upstream call the shared cache path is briefly redirected. Crash recovery requires another RegionCode access attempt; power loss and forced termination are not guaranteed safe.

Bank-app compatibility remains unverified.
