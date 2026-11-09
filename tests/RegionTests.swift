// SPDX-License-Identifier: GPL-3.0-only
// Temporary files only. No system cache, sandbox escape, signing, or device access.
import Foundation

struct TestFailure: Error { let message: String }
func expect(_ condition: Bool, _ message: String) throws {
    if !condition { throw TestFailure(message: message) }
}
func expectFailure(_ message: String, _ operation: () async throws -> Void) async throws {
    do { try await operation() }
    catch is TestFailure { throw TestFailure(message: message) }
    catch { return }
    throw TestFailure(message: message)
}
final class Trace: @unchecked Sendable {
    var writes = 0
    var released: [Int64] = []
}

@main struct RegionTests {
    static func bytes(code: String? = "CH", identity: String = "fixture-device") throws -> Data {
        var extra: [String: Any] = [
            "zHeENZu+wbg7PUprwNwBWg": "CH/A",
            "yK+xavymRGZ3xWc1tb8XDg": "CH/A",
            "re6Zb+zwFKJNlkQTUeT+/w": identity,
            "untouched": ["boolean": true, "integer": 1, "real": 1.25,
                          "bytes": Data([0, 255]), "date": Date(timeIntervalSince1970: 1000),
                          "array": ["hello", 3]] as [String: Any]
        ]
        extra[RegionDocument.key] = code
        return try PropertyListSerialization.data(fromPropertyList: [
            "CacheExtra": extra, "CacheData": Data([4, 3, 2, 1]), "CacheUUID": "fixture-layout",
            "unrelatedRoot": ["value": 7]
        ], format: .binary, options: 0)
    }

    static func main() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("RegionTests-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let input = try bytes()
        let original = try RegionDocument(data: input)

        for region in Region.allCases {
            var edited = original
            edited.setCode(region.rawValue)
            try edited.validateRegionOnlyChange(from: original)
            let readback = try RegionDocument(data: edited.encoded())
            try expect(readback.code == region.rawValue, "Each preset writes its exact code")
            var restored = readback
            restored.setCode(original.code)
            try expect(restored.matches(original), "Every preset preserves both sales suffixes, CacheData and nested types")
        }
        try expect(!RegionDocument.valuesEqual(NSNumber(value: true), NSNumber(value: 1)), "Do not conflate Bool and Int")
        try expect(!RegionDocument.valuesEqual(NSNumber(value: 1.0), NSNumber(value: 1)), "Do not conflate Real and Int")
        var unrelated = original.root
        unrelated["CacheData"] = Data([0])
        let badEdit = try RegionDocument(data: PropertyListSerialization.data(fromPropertyList: unrelated, format: .binary, options: 0))
        try await expectFailure("Reject any unrelated change") { try badEdit.validateRegionOnlyChange(from: original) }
        try await expectFailure("Reject invalid MobileGestalt") { _ = try RegionDocument(data: Data("not a plist".utf8)) }
        var badExtra = original.extra
        badExtra[RegionDocument.key] = 123
        try await expectFailure("Reject a non-string region") {
            _ = try RegionDocument(data: PropertyListSerialization.data(fromPropertyList: ["CacheExtra": badExtra], format: .binary, options: 0))
        }
        print("PASS: six presets, only-region validation, typed roundtrip, malformed inputs")

        let device = directory.appendingPathComponent("device.plist")
        let backups = directory.appendingPathComponent("Backups")
        try input.write(to: device)
        let trace = Trace()
        let store = RegionStore(deviceURL: device, backupDirectory: backups, deviceID: "owner",
                                acquire: { 0 }, release: { trace.released.append($0) },
                                writeData: { data, url in
            trace.writes += 1
            let saved = try FileManager.default.contentsOfDirectory(at: backups, includingPropertiesForKeys: nil)
                .filter { $0.lastPathComponent.hasPrefix("Before-") }
            try expect(!saved.isEmpty, "Backup must exist before writer runs")
            try data.write(to: url)
        })
        let first = try await store.read()
        try expect(first.originalCode == "CH", "First read records actual code")
        try expect(FileManager.default.fileExists(atPath: backups.appendingPathComponent("OriginalBackup.plist").path), "First read saves original")
        _ = try await store.read()
        try expect(try FileManager.default.contentsOfDirectory(atPath: backups.path).count == 1, "Repeated reads keep one original")
        let applied = try await store.apply(.unitedStates, expected: first)
        try expect(applied.document.code == "LL" && applied.originalCode == "CH", "Apply retains original")
        try expect(try RegionDocument(data: Data(contentsOf: device)).matches(applied.document), "Readback equals disk")
        try expect(try await store.exportOriginal(expected: applied) == input, "Export keeps exact initial bytes")
        try await expectFailure("Reject stale snapshot before writer") { _ = try await store.apply(.japan, expected: first) }
        try expect(trace.writes == 1, "Stale writes never run")
        let reopened = RegionStore(deviceURL: device, backupDirectory: backups, deviceID: "owner", acquire: { 1 }, release: { _ in })
        let loaded = try await reopened.read()
        let restored = try await reopened.apply(nil, expected: loaded)
        try expect(restored.document.matches(original), "Restore after reopening restores only original code")
        _ = try await store.apply(.mainlandChina, expected: restored)
        try expect(trace.writes == 1, "No-op does not call writer")
        try expect(trace.released.allSatisfy { $0 == 0 } && trace.released.count == 5, "Every acquired zero handle is released, even on failure")
        print("PASS: durable original, before-write backup, readback, stale rejection, reopen/restore, export, no-op, scoped release")

        let foreign = RegionStore(deviceURL: device, backupDirectory: backups, deviceID: "someone-else", acquire: { 0 }, release: { _ in })
        try await expectFailure("Reject another installation's original") { _ = try await foreign.read() }
        let foreignBytes = try bytes(identity: "different-device")
        try foreignBytes.write(to: device)
        try await expectFailure("Reject changed device identity") { _ = try await store.read() }
        try input.write(to: device)

        for partialWrite in [false, true] {
            let fixture = directory.appendingPathComponent(partialWrite ? "partial.plist" : "throws.plist")
            try input.write(to: fixture)
            let broken = RegionStore(deviceURL: fixture,
                                     backupDirectory: directory.appendingPathComponent(UUID().uuidString),
                                     deviceID: "owner", acquire: { 1 }, release: { _ in }, writeData: { _, url in
                if partialWrite { try Data([0, 1]).write(to: url) }
                else { throw RegionFailure("simulated write error") }
            })
            let snapshot = try await broken.read()
            try await expectFailure("Recover failed or partial write") { _ = try await broken.apply(.japan, expected: snapshot) }
            try expect(try Data(contentsOf: fixture) == input, "Rollback restores exact bytes")
        }
        print("PASS: foreign original/device rejection, write error recovery, corrupt readback recovery")

        let absentDevice = directory.appendingPathComponent("absent.plist")
        let absentBytes = try bytes(code: nil)
        try absentBytes.write(to: absentDevice)
        let absent = RegionStore(deviceURL: absentDevice,
                                 backupDirectory: directory.appendingPathComponent("AbsentBackups"),
                                 deviceID: "owner", acquire: { 0 }, release: { _ in })
        let absentFirst = try await absent.read()
        let absentApplied = try await absent.apply(.unitedStates, expected: absentFirst)
        let absentRestored = try await absent.apply(nil, expected: absentApplied)
        try expect(absentRestored.document.code == nil && absentRestored.document.matches(try RegionDocument(data: absentBytes)), "Restore removes an originally absent key")

        let originalURL = backups.appendingPathComponent("OriginalBackup.plist")
        try Data("corrupt".utf8).write(to: originalURL)
        try await expectFailure("Corrupt original blocks writing") { _ = try await store.apply(.japan, expected: restored) }
        try expect(trace.writes == 1 && (try Data(contentsOf: device)) == input, "No system write after original corruption")
        try FileManager.default.removeItem(at: originalURL)
        try await expectFailure("Missing original blocks writing") { _ = try await store.apply(.japan, expected: restored) }
        let blocked = directory.appendingPathComponent("not-a-directory")
        try Data([0]).write(to: blocked)
        let blockedStore = RegionStore(deviceURL: device, backupDirectory: blocked,
                                       deviceID: "owner", acquire: { 0 }, release: { _ in },
                                       writeData: { _, _ in throw TestFailure(message: "Writer must never run") })
        try await expectFailure("Backup failure prevents edits") { _ = try await blockedStore.read() }
        print("PASS: absent-key restore, corrupt/missing original rejection, unavailable backup storage")
    }
}
