import Foundation
struct Failure: Error { let message: String }
func check(_ condition: Bool, _ message: String) throws {
    if !condition { throw Failure(message: message) }
}
@main struct RegionTests {
    static func fixture(_ code: String?) throws -> Data {
        var extra: [String: Any] = ["zHeENZu+wbg7PUprwNwBWg": "CH/A", "unchanged": [true, 2],
                                  "re6Zb+zwFKJNlkQTUeT+/w": "fixture"]
        extra[GestaltKeys.regionCode] = code
        return try PropertyListSerialization.data(fromPropertyList: ["CacheExtra": extra, "CacheData": Data([1,2,3])], format: .binary, options: 0)
    }
    static func main() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        for oldCode in ["CH", nil] as [String?] {
            for upgrading in [false, true] {
                let folder = root.appendingPathComponent(UUID().uuidString)
                let backups = folder.appendingPathComponent("Backups")
                try FileManager.default.createDirectory(at: backups, withIntermediateDirectories: true)
                let device = folder.appendingPathComponent("device.plist")
                let original = try fixture(oldCode)
                try (upgrading ? fixture("LL") : original).write(to: device)
                if upgrading {
                    let legacy: [String: Any] = ["version": 1, "deviceID": "owner", "data": original]
                    try PropertyListSerialization.data(fromPropertyList: legacy, format: .binary, options: 0)
                        .write(to: backups.appendingPathComponent("OriginalBackup.plist"))
                }
                let store = RegionStore(deviceURL: device, backupDirectory: backups, deviceID: "owner", acquire: { 0 }, release: { _ in })
                var snapshot = try await store.read()
                try check(snapshot.originalCode == oldCode, "Preserve original code and legacy migration")
                for region in Region.allCases {
                    snapshot = try await store.apply(region, expected: snapshot)
                    try check(snapshot.document.code == region.rawValue, "Region applied through upstream store")
                    var restored = snapshot.document
                    restored.set(oldCode, for: GestaltKeys.regionCode)
                    try check(restored.matches(try GestaltDocument(data: original)), "Other fields preserved")
                }
                let reopened = RegionStore(deviceURL: device, backupDirectory: backups, deviceID: "owner", acquire: { 0 }, release: { _ in })
                let loaded = try await reopened.read()
                let restored = try await reopened.apply(nil, expected: loaded)
                try check(restored.document.matches(try GestaltDocument(data: original)), "Original restore after reopening")
                try check(try await reopened.exportOriginal(expected: restored) == original, "Original export preserves exact bytes")
            }
        }
        print("PASS: six regions via upstream, unrelated values, restore, absent keys, 1.0.0 migration and export")
    }
}
