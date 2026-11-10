import Foundation

@main struct RegionScopeTests {
    struct Failure: Error { let message: String }
    static func expect(_ condition: Bool, _ message: String) throws {
        if !condition { throw Failure(message: message) }
    }
    static func main() async throws {
        guard let korea = RegionPreset.all.first(where: { $0.id == "KR" }) else { throw Failure(message: "Missing Korean preset") }
        try expect(korea.code == "KH" && korea.info == "KH/A", "Korea uses KH / KH/A")
        let fm = FileManager.default
        let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: directory) }
        var cases = 0
        for suffixKeys in [[], [GestaltKeys.regionInfo], [GestaltKeys.legacyRegionInfo], [GestaltKeys.regionInfo, GestaltKeys.legacyRegionInfo]] {
            var extra: [String: Any] = [GestaltKeys.regionCode: "KH", "untouched": Data([0, 255]), "integer": NSNumber(value: UInt64.max)]
            for key in suffixKeys { extra[key] = "KH/A" }
            let root: [String: Any] = ["CacheExtra": extra, "CacheUUID": "region-scope-fixture", "CacheVersion": 1,
                                       "CacheData": Data([0, 1, 2]), "OtherRoot": "preserve"]
            let bytes = try PropertyListSerialization.data(fromPropertyList: root, format: .binary, options: 0)
            let original = try GestaltDocument(data: bytes)
            for sales in RegionPreset.all {
                for region in RegionPreset.all {
                    var edited = original
                    edited.applyRegion(salesRegion: sales, regionCode: region)
                    var expected = extra
                    if sales.id != "keep" {
                        expected[GestaltKeys.regionCode] = sales.code
                        for key in suffixKeys.isEmpty ? [GestaltKeys.regionInfo] : suffixKeys { expected[key] = sales.info }
                    }
                    if region.id != "keep" { expected[GestaltKeys.regionCode] = region.code }
                    var expectedRoot = root
                    expectedRoot["CacheExtra"] = expected
                    try expect(GestaltDocument.valuesEqual(edited.root, expectedRoot), "Only the selected regional fields change")
                    try expect(try GestaltDocument(data: edited.encoded()).matches(edited), "Regional choices survive binary plist roundtrip")
                    cases += 1
                }
            }
            let device = directory.appendingPathComponent("device-\(suffixKeys.count)-\(cases).plist")
            try bytes.write(to: device)
            let backups = directory.appendingPathComponent("backups-\(cases)")
            let store = GestaltFileStore(deviceURL: device, backupDirectory: backups, deviceID: "previous-installation", acquire: { 1 }, release: { _ in })
            let snapshot = try await store.loadDevice()
            var edited = snapshot.document
            guard let us = RegionPreset.all.first(where: { $0.id == "US" }),
                  let japan = RegionPreset.all.first(where: { $0.id == "JP" }) else { throw Failure(message: "Missing regional presets") }
            edited.applyRegion(salesRegion: us, regionCode: japan)
            try expect(edited.extra[GestaltKeys.regionCode] as? String == "J", "Explicit code overrides sales preset code")
            let committed = try await store.commit(edited, expected: snapshot)
            let reopened = GestaltFileStore(deviceURL: device, backupDirectory: backups, deviceID: "previous-installation", acquire: { 1 }, release: { _ in })
            let loaded = try await reopened.loadDevice()
            try expect(loaded.document.matches(committed.document), "Both regional selections persist across store reopening")
            var korean = loaded.document
            korean.applyRegion(salesRegion: korea, regionCode: korea)
            _ = try await reopened.commit(korean, expected: loaded)
            let returnedToKorea = try await reopened.loadDevice()
            try expect(returnedToKorea.document.extra[GestaltKeys.regionCode] as? String == "KH", "Korean code persists after changing back from foreign values")
            for key in suffixKeys.isEmpty ? [GestaltKeys.regionInfo] : suffixKeys {
                try expect(returnedToKorea.document.extra[key] as? String == "KH/A", "Korean sales suffix persists for modern/legacy layouts")
            }
            let records = try await reopened.backups()
            guard let initial = records.sorted(by: { $0.date < $1.date }).first else { throw Failure(message: "Missing original backup") }
            let backup = try GestaltDocument(data: await reopened.backupData(initial))
            try expect(backup.matches(original), "Original backup survives app update with same identity and path")
            let restored = try await reopened.commit(backup, expected: returnedToKorea, restoring: initial)
            try expect(restored.document.matches(original), "Original restore restores both region values")
        }
        print("PASS: \(cases) regional selection/suffix combinations, write/reopen/backup/restore for four layouts")
    }
}
