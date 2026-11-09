// SPDX-License-Identifier: GPL-3.0-only
// Region-only adapter. Device writes/backups/readback/rollback use unchanged GestaltFileStore.
import Foundation
struct RegionSnapshot: @unchecked Sendable {
    let upstream: DocumentSnapshot
    var data: Data { upstream.data }
    var document: GestaltDocument { upstream.document }
    var originalCode: String? { upstream.originalValue(for: GestaltKeys.regionCode) as? String }
}
private struct LegacyBackup: Codable {
    let version: Int
    let deviceID: String
    let data: Data
}
actor RegionStore {
    private let files: GestaltFileStore
    private let directory: URL
    private let deviceID: String
    init(deviceURL: URL, backupDirectory: URL, deviceID: String,
         acquire: @escaping @Sendable () throws -> Int64,
         release: @escaping @Sendable (Int64) -> Void,
         writeData: @escaping @Sendable (Data, URL) throws -> Void = { try $0.write(to: $1) }) {
        directory = backupDirectory
        self.deviceID = deviceID
        files = GestaltFileStore(deviceURL: deviceURL, backupDirectory: backupDirectory,
                                 deviceID: deviceID, acquire: acquire, release: release, writeData: writeData)
    }
    private func legacy(for document: GestaltDocument) throws -> LegacyBackup? {
        let url = directory.appendingPathComponent("OriginalBackup.plist")
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        let record = try PropertyListDecoder().decode(LegacyBackup.self, from: Data(contentsOf: url))
        let original = try GestaltDocument(data: record.data)
        guard record.version == 1, record.deviceID == deviceID, original.matchesIdentity(document) else {
            throw GestaltFailure("1.0.0 백업의 기기 정보가 일치하지 않습니다.")
        }
        return record
    }
    func read() async throws -> RegionSnapshot {
        let loaded = try await files.loadDevice()
        let journal = directory.appendingPathComponent("OriginalValues.plist")
        // Import 1.0.0 metadata only; never write the device file during migration.
        if !FileManager.default.fileExists(atPath: journal.path), let old = try legacy(for: loaded.document) {
            let original = try GestaltDocument(data: old.data)
            var identity: [String: String] = [:]
            for key in ["re6Zb+zwFKJNlkQTUeT+/w", "VasUgeSzVyHdB27g2XpN0g"] {
                if let value = loaded.document.extra[key] as? String { identity[key] = value }
            }
            let record: [String: Any] = ["version": 1, "deviceID": deviceID, "identity": identity,
                "values": [GestaltKeys.regionCode: OriginalField(value: original.extra[GestaltKeys.regionCode]).plist]]
            let data = try PropertyListSerialization.data(fromPropertyList: record, format: .binary, options: 0)
            try data.write(to: journal, options: .atomic)
            guard try Data(contentsOf: journal) == data else { throw GestaltFailure("백업 이전 검증에 실패했습니다.") }
            return RegionSnapshot(upstream: try await files.loadDevice())
        }
        return RegionSnapshot(upstream: loaded)
    }
    func apply(_ region: Region?, expected: RegionSnapshot) async throws -> RegionSnapshot {
        var edited = expected.document
        if let region { edited.applyRegion(code: region.rawValue) }
        else { edited.set(expected.upstream.originalValue(for: GestaltKeys.regionCode), for: GestaltKeys.regionCode) }
        try edited.validateRegionOnlyChange(from: expected.document)
        if edited.matches(expected.document) { return expected }
        return RegionSnapshot(upstream: try await files.commit(edited, expected: expected.upstream))
    }
    func exportOriginal(expected: RegionSnapshot) async throws -> Data {
        if let old = try legacy(for: expected.document) { return old.data }
        let backups = try await files.backups().sorted { $0.date < $1.date }
        guard let original = backups.first(where: { $0.source == .device && $0.deviceID == deviceID }) else {
            throw GestaltFailure("내보낼 최초 백업이 없습니다.")
        }
        return try await files.backupData(original)
    }
}
