# Build 6 validation

2026-11-10. RegionCode 1.0.1 (6), derived from GestaltX 1.0.4 commit `c27895458e72e08ec2e3716ec0f7d605438d1b2f`.

App source commit: `b1f108fac868ecd3f42a64e394a0296908353306`.
[Successful Actions run](https://github.com/ca1ebo/RegionCode/actions/runs/42771873438), job `129681327639`, artifact `13742431772`.
macOS 15.8.2, Xcode 26.3, iPhoneOS Release arm64 build.

## Source checks

- 55 copied upstream files match their recorded SHA-256 hashes.
- GestaltManager matches upstream after normalizing only the existing installation-ID key and backup directory constants. Access acquisition, regional preview, apply, original-value journal, backup, restore and failure handling remain original.
- Both regional picker sections and ChangeReviewView match the original source (picker indentation ignored).
- The UI exposes only regionCodeID and regionID selections; other presets, arbitrary field editing, import handling, respring and session logs have no UI entry points.
- The original project has been pruned to one app target. File associations, import URL scheme and share extension are absent.
- Supporting original types remain where required by the unchanged manager. Their presence is not an additional selectable feature.

## macOS tests

All 12 test executables passed. Original DocumentTests includes the original WAPITests extension; those dependency tests do not expose WAPI in the app.

- Original document/store suite: typed plist preservation, write/readback, durable originals/backups, stale write rejection, foreign backup rejection, failure rollback, failed-backup write prevention and access release.
- Original backup integrity/layout suites: SHA-256 tampering detection, truncation, old metadata without digest, cache UUID/version/length rejection and compatible restore.
- Original artwork, integer and field precision suites.
- Original shared-inbox, shared-queue, identity, device-proof and coordinated-read dependency suites.
- RegionScopeTests: 256 combinations of the eight original choices in each regional menu across four suffix layouts (neither, modern, legacy, both), unrelated-value preservation and plist roundtrip.
- RegionScopeTests: real temporary-file write/reopen/backup/full restore for each suffix layout using unchanged GestaltFileStore. Stable identity/path are exercised; an actual LiveContainer app update was not performed here.

Two initial CI attempts stopped before packaging: macOS system Bash rejected an empty optional array, then the added restore fixture lacked required CacheUUID metadata. Only the test runner and test fixture were corrected; original app safeguards were not changed.

## Delivered package

- IPA: `RegionCode-1.0.1-build6.ipa`
- SHA-256: `10bf8449ef880e025d668c0ee5130a21ec35b2c4ad5d6165ebd5e6a7488a6dce`
- Actions artifact ZIP SHA-256 matches GitHub: `f676b780bdbf5f6af2678fd343fe765bd06bbeaf3efae15dd0c78642fcba3cce`
- Artifact and IPA ZIP CRC checks passed.
- Info.plist: RegionCode, 1.0.1, build 6, stable bundle ID `dev.ca1ebo.regioncode.rfbb49c72327b`.
- Executable: arm64 Mach-O, ad-hoc CodeDirectory, embedded group `group.dev.ca1ebo.regioncode.rfbb49c72327b`, no developer Team ID.
- CI codesign strict verification passed. No embedded share extension or document/URL import associations.
- Original `usableAppGroups` selector is present; previous `RegionModel` and `LCSharedUtils` adapter are absent.
- Korean resources contain regional code, sales region, keep-current and change-review translations.

Warnings: upstream deprecated Mach-O section lookup, Xcode's absent AppIntents metadata notice, and legacy codesign entitlement-output syntax. None prevented compilation or signature verification.

## Not verified

This build has not been run on the user's physical iPhone in LiveContainer. Earlier derivative builds were reported to open/read on that device, but that does not establish build 6 behavior. No real system plist was written during tests; tests use temporary fixtures. Camera shutter behavior and banking-app detection were not tested or guaranteed.
