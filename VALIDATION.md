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

## Prepared, not executed

`tests/RegionTests.swift` tests temporary files only. It covers every region, unrelated-field/type preservation,
malformed input, first and pre-write backups, readback, stale snapshots, scoped access release, export,
reopening/restoring, no-op writes, foreign originals/device identifiers, failed/partial write rollback,
absent-key restoration, corrupt/missing originals and unavailable backup storage.

`scripts/test.sh` compiles and runs those tests with a Mac Swift compiler.
`scripts/build-ipa.sh` then builds iPhone Release, embeds an ad-hoc entitlement request and packages the IPA.
`.github/workflows/build.yml` runs the same steps on a macOS runner, manually triggered.

## Not verified / required next

- Swift test execution and iOS compile: this machine has neither Swift nor Xcode.
- Actual IPA production and ad-hoc signature inspection: requires the Mac build script to finish.
- SideStore re-sign/install: verify the installed process actually has an accessible dedicated App Group.
- iPhone 17 Pro / iOS 27.0 reading, writing, reboot persistence and restore.
- UI layout/VoiceOver on a device or Simulator.
- LiveContainer: not supported/verified as a substitute for a directly signed app with its dedicated group.
- Any Apple service activation, future bank-app detection or signing-account behavior.

The user authorized a new private GitHub repository and macOS Actions build.
`ca1ebo/RegionCode` was created as private; source upload and workflow execution are pending at this checkpoint.
The source package is not an installable IPA, and no claim of successful device operation is made.
