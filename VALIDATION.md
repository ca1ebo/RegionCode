# Build 7 validation

2026-11-10. RegionCode 1.0.1 (7), derived from GestaltX 1.0.4 commit `c27895458e72e08ec2e3716ec0f7d605438d1b2f`.

App source commit: `65e9a45a1ea2aa3515429d932643a44e3b113260`.
[Successful Actions run](https://github.com/ca1ebo/RegionCode/actions/runs/42774265977), job `129688975885`, artifact `13743217097`.
macOS 15.8.2, Xcode 26.3, iPhoneOS Release arm64 build.

## Requested changes

- Added Korea to both regional menus: KH / KH/A, with a Korean label and translations in all eight existing locales.
- Removed only the About screen Special Thanks section. Existing credits, copyright and license resources remain.
- About GitHub Repository now links to https://github.com/ca1ebo/RegionCode.
- Kept version 1.0.1 and the existing bundle ID/backup path; incremented build number to 7.

## Source checks

- 45 copied upstream files match their recorded SHA-256 hashes.
- GestaltManager matches upstream after normalizing only the existing installation-ID key and backup directory constants. Access acquisition, regional preview, apply, original-value journal, backup, restore and failure handling remain original.
- Both regional picker sections and ChangeReviewView match the original source (picker indentation ignored). Capabilities.swift matches upstream after removing exactly the added Korean preset row.
- The UI exposes only regionCodeID and regionID selections; other presets, arbitrary field editing, import handling, respring and session logs have no UI entry points.
- The original project has been pruned to one app target. File associations, import URL scheme and share extension are absent.
- Supporting original types remain where required by the unchanged manager. Their presence is not an additional selectable feature.

## macOS tests

All 12 test executables passed. Original DocumentTests includes the original WAPITests extension; those dependency tests do not expose WAPI in the app.

- Original document/store suite: typed plist preservation, write/readback, durable originals/backups, stale write rejection, foreign backup rejection, failure rollback, failed-backup write prevention and access release.
- Original backup integrity/layout suites: SHA-256 tampering detection, truncation, old metadata without digest, cache UUID/version/length rejection and compatible restore.
- Original artwork, integer and field precision suites.
- Original shared-inbox, shared-queue, identity, device-proof and coordinated-read dependency suites.
- RegionScopeTests: 324 combinations of nine choices (the original eight plus Korea) in each regional menu across four suffix layouts (neither, modern, legacy, both), unrelated-value preservation and plist roundtrip.
- RegionScopeTests: real temporary-file write/reopen, a return from foreign settings to KH / KH/A using the Korean preset, and backup/full restore for each suffix layout using unchanged GestaltFileStore. Stable identity/path are exercised; an actual LiveContainer app update was not performed here.


## Delivered package

- IPA: `RegionCode-1.0.1-build7.ipa`
- SHA-256: `d3832671e6a301de0c456625f12acd27c07a403be8705a97162d0df8ed9c0994`
- Actions artifact ZIP SHA-256 matches GitHub: `eb9bd6a0293e99f5d15d3936c180256b8eb0147151e28093fa8c4c629c7f46b7`
- Artifact and IPA ZIP CRC checks passed.
- Info.plist: RegionCode, 1.0.1, build 7, stable bundle ID `dev.ca1ebo.regioncode.rfbb49c72327b`.
- Executable: arm64 Mach-O, ad-hoc CodeDirectory, embedded group `group.dev.ca1ebo.regioncode.rfbb49c72327b`, no developer Team ID.
- CI codesign strict verification passed. No embedded share extension or document/URL import associations.
- Original `usableAppGroups` selector is present; previous `RegionModel` and `LCSharedUtils` adapter are absent.
- Korean resources contain regional code, sales region, keep-current, change-review and South Korea = 한국 translations. The compiled binary contains the requested ca1ebo/RegionCode repository URL.

Warnings: upstream deprecated Mach-O section lookup, Xcode's absent AppIntents metadata notice, and legacy codesign entitlement-output syntax. None prevented compilation or signature verification.

## Not verified

This build has not been run on the user's physical iPhone in LiveContainer. Earlier derivative builds were reported to open/read on that device, but that does not establish build 7 behavior. No real system plist was written during tests; tests use temporary fixtures. Camera shutter behavior and banking-app detection were not tested or guaranteed.
