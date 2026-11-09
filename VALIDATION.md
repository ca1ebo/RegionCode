# Validation — 2026-11-10 (Asia/Seoul)

## Passed on the Windows authoring machine

- Parsed all source Info/entitlement plists, scheme/workspace XML, asset JSON and workflow YAML.
- Checked Debug/Release Bundle IDs, version/build numbers, and matching App Group placeholders.
- Checked the explicit Info.plist is excluded from automatic resource membership.
- Checked the application has exactly the five region-only Swift source files and no URL-scheme registration.
- Checked bundled and repository GPL license copies match.
- Checked shell scripts use LF; `bash -n` passed for both build/test scripts (Git Bash, syntax-only).
- Checked the custom icon is opaque RGB, 1024 × 1024.
- Reviewed region writes, original-code restore, backup failure, stale-read rejection, readback and rollback paths.
- Original GestaltX checkout was not modified.

## Passed on GitHub Actions macOS / Xcode 26.3

`tests/RegionTests.swift` tests temporary files only. It covers every region, unrelated-field/type preservation,
malformed input, first and pre-write backups, readback, stale snapshots, scoped access release, export,
reopening/restoring, no-op writes, foreign originals/device identifiers, failed/partial write rollback,
absent-key restoration, corrupt/missing originals and unavailable backup storage.

All four printed test groups passed (the groups contain multiple cases/assertions):

```
PASS: six presets, only-region validation, typed roundtrip, malformed inputs
PASS: durable original, before-write backup, readback, stale rejection, reopen/restore, export, no-op, scoped release
PASS: foreign original/device rejection, write error recovery, corrupt readback recovery
PASS: absent-key restore, corrupt/missing original rejection, unavailable backup storage
```

- `scripts/build-ipa.sh` completed: **BUILD SUCCEEDED**, Release / arm64 / iOS 26.2 SDK.
- Ad-hoc codesign verification and the build-script entitlement comparison passed.
- IPA was downloaded and its ZIP integrity, arm64 Mach-O, embedded entitlement request, Bundle ID/version,
  bundled license and absence of app extensions/external frameworks were checked on Windows.
- This verifies a request for a dedicated App Group, not a grant on a real iPhone after SideStore re-signing.

Repository: https://github.com/ca1ebo/RegionCode (private)

Built application source: `19e47fb9d6f9d88b5af27ddb4dd615e406c90b2d`

Run: https://github.com/ca1ebo/RegionCode/actions/runs/42655906973

Artifact: `13691544675`, `RegionCode-1.0.0`

IPA SHA256: `70281dc61a56ae2cb6facd189f8dbe297f6c728f6170d88fb5fce6e388949874`

Artifact ZIP SHA256: `8ae0eee129fd03cb401400cfc89d95515e390476b9cf24bfc141b286d533919e`

Non-blocking build/tool warnings: AppIntents metadata extraction was skipped (no AppIntents dependency);
portrait-only iPad orientation validation warning; deprecated codesign `:-` output syntax; Actions v4
Node 20 runtime warning (GitHub forced the actions to Node 24). The requested iPhone build succeeded.
No claim of tested iPad layout is made. Documentation was updated after the build; application source is unchanged.

## Not verified / required next

- SideStore re-sign/install: verify the installed process actually has an accessible dedicated App Group.
- iPhone 17 Pro / iOS 27.0 reading, writing, reboot persistence and restore.
- UI layout/VoiceOver on a device or Simulator.
- LiveContainer: not supported/verified as a substitute for a directly signed app with its dedicated group.
- Any Apple service activation, future bank-app detection or signing-account behavior.

The user authorized the new private GitHub repository, source upload and macOS Actions build.
The source package and separately produced IPA are available. No claim of successful real-device operation is made.
