import Foundation

struct Failure: Error { let message: String }
func check(_ condition: Bool, _ message: String) throws {
    if !condition { throw Failure(message: message) }
}

@main struct RegionTests {
    static func fixture(_ code: String?) throws -> Data {
        var extra: [String: Any] = [GestaltKeys.regionInfo: "CH/A", GestaltKeys.legacyRegionInfo: "CH/A",
                                  "unchanged": [true, 2], "re6Zb+zwFKJNlkQTUeT+/w": "fixture"]
        extra[GestaltKeys.regionCode] = code
        return try PropertyListSerialization.data(fromPropertyList: ["CacheExtra": extra, "CacheData": Data([1,2,3])], format: .binary, options: 0)
    }

    @MainActor static func main() async throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: root) }
        for oldCode in ["CH", nil] as [String?] {
            for upgrading in [false, true] {
                let folder = root.appendingPathComponent(UUID().uuidString)
                try fm.createDirectory(at: folder, withIntermediateDirectories: true)
                let device = folder.appendingPathComponent("device.plist")
                let original = try fixture(oldCode)
                let originalDocument = try GestaltDocument(data: original)
                try original.write(to: device)
                func files() -> GestaltFileStore {
                    GestaltFileStore(deviceURL: device, backupDirectory: folder.appendingPathComponent("Backups"), deviceID: "owner", acquire: { 0 }, release: { _ in })
                }
                if upgrading {
                    let previous = files()
                    let loaded = try await previous.loadDevice()
                    var edited = loaded.document
                    edited.applyRegion(code: "LL")
                    _ = try await previous.commit(edited, expected: loaded)
                }
                let store = files()
                let model = RegionModel(files: store, deviceID: "owner")
                await model.read()
                try check(model.snapshot != nil && model.originalCode == oldCode, "Load original values including existing 1.0.1 journals")
                for region in RegionPreset.all where region.id != "keep" {
                    model.regionCodeID = region.id
                    await model.apply(restoring: false)
                    try check(model.currentCode == region.code, "Selected region applied through actual UI model")
                    var restored = model.snapshot!.document
                    restored.set(oldCode, for: GestaltKeys.regionCode)
                    try check(restored.matches(originalDocument), "Both sales regions, CacheData and every unrelated value preserved")
                }
                let count = try await store.backups().count
                await model.apply(restoring: false)
                try check(try await store.backups().count == count, "Repeated selection does not write or create another backup")

                let reopened = RegionModel(files: files(), deviceID: "owner")
                await reopened.read()
                await reopened.apply(restoring: true)
                try check(reopened.currentCode == oldCode && reopened.snapshot != nil, "Restore original code or original absence after reopening")
                try check(try reopened.snapshot!.document.matches(originalDocument), "Restore preserves the complete document")
                await reopened.exportOriginal()
                try check(reopened.sharedBackup != nil, "Export available")
                try check(try Data(contentsOf: reopened.sharedBackup!.url) == original, "Export exact initial backup bytes")
                try fm.removeItem(at: reopened.sharedBackup!.url)

                let beforeInvalid = try Data(contentsOf: device)
                reopened.regionCodeID = "invalid"
                await reopened.apply(restoring: false)
                try check(reopened.snapshot == nil && reopened.message != nil, "Invalid selection reports an error")
                try check(try Data(contentsOf: device) == beforeInvalid, "Invalid selection does not write")

                await reopened.read()
                var external = reopened.snapshot!.document
                external.set("external edit", for: "unrelated")
                let externalBytes = try external.encoded()
                try externalBytes.write(to: device)
                reopened.regionCodeID = "UK"
                await reopened.apply(restoring: false)
                try check(reopened.snapshot == nil && reopened.message != nil, "Stale data stops the UI write")
                try check(try Data(contentsOf: device) == externalBytes, "Stale UI does not overwrite outside changes")
            }
        }
        print("PASS: actual region UI model, six upstream regions, both sales suffixes and unrelated values, no-op, original restore, existing journals, backup export and stale/invalid rejection")
    }
}
