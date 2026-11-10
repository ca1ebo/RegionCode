import Foundation

struct Failure: Error { let message: String }
func check(_ condition: Bool, _ message: String) throws {
    if !condition { throw Failure(message: message) }
}

final class AccessCount: @unchecked Sendable {
    private let lock = NSLock()
    private var count = 0
    var value: Int {
        lock.lock(); defer { lock.unlock() }
        return count
    }
    func acquire() -> Int64 {
        lock.lock(); defer { lock.unlock() }
        count += 1
        return 0
    }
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
        for oldCode in ["CH", "KH", nil] as [String?] {
            for upgrading in [false, true] {
                let folder = root.appendingPathComponent(UUID().uuidString)
                try fm.createDirectory(at: folder, withIntermediateDirectories: true)
                let device = folder.appendingPathComponent("device.plist")
                let original = try fixture(oldCode)
                let originalDocument = try GestaltDocument(data: original)
                try original.write(to: device)
                let accesses = AccessCount()
                func files() -> GestaltFileStore {
                    GestaltFileStore(deviceURL: device, backupDirectory: folder.appendingPathComponent("Backups"), deviceID: "owner", acquire: { accesses.acquire() }, release: { _ in })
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
                try check(model.regionCodeID == "keep", "Startup defaults to upstream Keep Current, not US")
                let beforeStartup = try Data(contentsOf: device)
                await model.autoRead()
                try check(model.snapshot != nil && model.originalCode == oldCode, "Load original values including existing 1.0.1 journals")
                try check(model.regionCodeID == "keep" && model.selectedCode == model.currentCode, "Keep Current also preserves KH and missing codes")
                try check(try Data(contentsOf: device) == beforeStartup, "Automatic read never changes the device region")
                let afterStartup = accesses.value
                model.regionCodeID = "US"
                await model.autoRead()
                try check(accesses.value == afterStartup && model.regionCodeID == "US", "Repeat appearance does not reread or discard a staged selection")
                await model.read()
                try check(accesses.value == afterStartup + 1 && model.regionCodeID == "keep", "Manual reread remains available and resets selection like upstream")
                let beforeKeep = try await store.backups().count
                await model.apply(restoring: false)
                try check(try await store.backups().count == beforeKeep, "Keep Current does not create a write backup")
                try check(try Data(contentsOf: device) == beforeStartup, "Keep Current never substitutes the US code")
                for region in RegionPreset.all where region.id != "keep" {
                    let beforeCode = model.currentCode
                    model.regionCodeID = region.id
                    await model.apply(restoring: false)
                    try check(model.currentCode == region.code, "Selected region applied through actual UI model")
                    try check(model.regionCodeID == (beforeCode == region.code ? region.id : "keep"), "A real commit resets to Keep Current; a no-op preserves the selection like upstream")
                    var restored = model.snapshot!.document
                    restored.set(oldCode, for: GestaltKeys.regionCode)
                    try check(restored.matches(originalDocument), "Both sales regions, CacheData and every unrelated value preserved")
                }
                let count = try await store.backups().count
                await model.apply(restoring: false)
                try check(try await store.backups().count == count, "Repeated selection does not write or create another backup")

                let reopened = RegionModel(files: files(), deviceID: "owner")
                await reopened.read()
                reopened.regionCodeID = "US"
                let beforeExisting = accesses.value
                await reopened.autoRead()
                try check(accesses.value == beforeExisting && reopened.regionCodeID == "US", "Startup does not replace an already loaded document")
                await reopened.apply(restoring: true)
                try check(reopened.currentCode == oldCode && reopened.snapshot != nil, "Restore original code or original absence after reopening")
                try check(reopened.snapshot!.document.matches(originalDocument), "Restore preserves the complete document")
                try check(reopened.regionCodeID == "keep", "Restore resets selection to Keep Current")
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
        let failedAccesses = AccessCount()
        let unavailable = GestaltFileStore(deviceURL: root.appendingPathComponent("unavailable.plist"),
            backupDirectory: root.appendingPathComponent("failed-backups"), deviceID: "owner", acquire: {
                _ = failedAccesses.acquire()
                throw Failure(message: "Injected access denial")
            }, release: { _ in })
        let failed = RegionModel(files: unavailable, deviceID: "owner")
        await failed.autoRead()
        try check(failed.snapshot == nil && failed.message == nil && failedAccesses.value == 1, "Initial auto-read failure is silent like upstream")
        await failed.autoRead()
        try check(failedAccesses.value == 1, "Failed automatic read is attempted once per launch")
        await failed.read()
        try check(failedAccesses.value == 2 && failed.message != nil, "Manual retry reports the access error")
        print("PASS: automatic startup once, silent failure/manual retry, Keep Current with KH/absent codes, six upstream regions, unchanged unrelated values, restore, existing journals, export and stale/invalid rejection")
    }
}
