# 1.0.1 LiveContainer build 3 validation — 2026-11-10

Seven upstream core files remain byte-identical to GestaltX commit 601be665cf31a94d80480de2bdb2f2ac98829e26. Original document tests remain unchanged.

New checks cover host-cache preservation on success, negative handles and exceptions; token release when restoration fails; retained cache recovery after interruption; preserving concurrent writes; rejecting foreign symlinks; and locking simultaneous RegionCode accesses. Native tests cover LiveContainer host-group discovery in classic/multitasking modes and invalid host responses.

macOS test/build: pending for build 3. Passing build 2 results do not validate this change.

LiveContainer on-device execution, host signing/entitlement discovery, real private-API access and region changes on iOS 27.0 remain unverified. Other LiveContainer processes do not honor our lock and must be closed before use. During the upstream call the shared cache path is briefly redirected. Crash recovery requires another RegionCode access attempt; power loss and forced termination are not guaranteed safe.

Bank-app compatibility remains unverified.
