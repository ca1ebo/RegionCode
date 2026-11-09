// SPDX-License-Identifier: GPL-3.0-only
// Adapted from GestaltX's backup/write/readback/rollback flow (huamidev, 2026).
// Modified 2026-11-10: device-only, region-only, no generic plist restore.
import Foundation

struct RegionSnapshot: @unchecked Sendable {
    let data: Data
    let document: RegionDocument
    let originalCode: String?
}

private struct OriginalBackup: Codable {
    let version: Int
    let deviceID: String
    let data: Data
}

actor RegionStore {
    private let deviceURL: URL
    private let backupDirectory: URL
    private let deviceID: String
    private let acquire: @Sendable () throws -> Int64
    private let release: @Sendable (Int64) -> Void
    private let writeData: @Sendable (Data, URL) throws -> Void

    init(deviceURL: URL, backupDirectory: URL, deviceID: String,
         acquire: @escaping @Sendable () throws -> Int64,
         release: @escaping @Sendable (Int64) -> Void,
         writeData: @escaping @Sendable (Data, URL) throws -> Void = { try $0.write(to: $1) }) {
        self.deviceURL = deviceURL
        self.backupDirectory = backupDirectory
        self.deviceID = deviceID
        self.acquire = acquire
        self.release = release
        self.writeData = writeData
    }

    private var originalURL: URL { backupDirectory.appendingPathComponent("OriginalBackup.plist") }

    private func withAccess<T>(_ operation: () throws -> T) throws -> T {
        let handle = try acquire()
        guard handle >= 0 else { throw RegionFailure("기기 설정에 접근할 수 없습니다. App Group 서명을 확인하세요.") }
        defer { release(handle) }
        return try operation()
    }

    private func original(for document: RegionDocument, creatingFrom data: Data? = nil) throws -> OriginalBackup {
        if !FileManager.default.fileExists(atPath: originalURL.path) {
            // Never invent a new baseline during a write if the saved original disappeared.
            guard let data else { throw RegionFailure("최초 백업이 없습니다. 다시 읽기를 먼저 실행하세요.") }
            let record = OriginalBackup(version: 1, deviceID: deviceID, data: data)
            let encoder = PropertyListEncoder()
            encoder.outputFormat = .binary
            try saveVerified(encoder.encode(record), to: originalURL)
        }
        let bytes = try Data(contentsOf: originalURL)
        let record = try PropertyListDecoder().decode(OriginalBackup.self, from: bytes)
        let saved = try RegionDocument(data: record.data)
        guard record.version == 1, record.deviceID == deviceID, saved.matchesIdentity(document) else {
            throw RegionFailure("최초 백업의 기기 정보가 일치하지 않습니다. 변경하지 않았습니다.")
        }
        return record
    }

    private func saveVerified(_ data: Data, to url: URL) throws {
        try FileManager.default.createDirectory(at: backupDirectory, withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
        guard try Data(contentsOf: url) == data else {
            throw RegionFailure("백업을 검증할 수 없어 변경을 중단했습니다.")
        }
    }

    func read() throws -> RegionSnapshot {
        try withAccess {
            let data = try Data(contentsOf: deviceURL)
            let document = try RegionDocument(data: data)
            let saved = try original(for: document, creatingFrom: data)
            return RegionSnapshot(data: data, document: document,
                                  originalCode: try RegionDocument(data: saved.data).code)
        }
    }

    // nil means restore the code recorded at this app's first successful read.
    func apply(_ region: Region?, expected: RegionSnapshot) throws -> RegionSnapshot {
        try withAccess {
            let current = try Data(contentsOf: deviceURL)
            guard current == expected.data else {
                throw RegionFailure("읽은 뒤 기기 설정이 바뀌었습니다. 다시 읽고 적용하세요.")
            }
            let before = try RegionDocument(data: current)
            let saved = try original(for: before)
            let originalCode = try RegionDocument(data: saved.data).code
            var edited = before
            edited.setCode(region?.rawValue ?? originalCode)
            try edited.validateRegionOnlyChange(from: before)
            if edited.matches(before) {
                return RegionSnapshot(data: current, document: before, originalCode: originalCode)
            }
            let output = try edited.encoded()
            let backup = backupDirectory.appendingPathComponent("Before-\(UUID().uuidString).plist")
            try saveVerified(current, to: backup)
            guard try Data(contentsOf: deviceURL) == current else {
                throw RegionFailure("백업 중 기기 설정이 바뀌었습니다. 다시 읽고 적용하세요.")
            }
            do {
                // Keep the original inode: the scoped extension may not allow atomic replacement.
                try writeData(output, deviceURL)
                let readback = try Data(contentsOf: deviceURL)
                let verified = try RegionDocument(data: readback)
                guard edited.matches(verified) else { throw RegionFailure("쓰기 결과가 일치하지 않습니다.") }
                return RegionSnapshot(data: readback, document: verified, originalCode: originalCode)
            } catch {
                do {
                    try current.write(to: deviceURL)
                    guard try Data(contentsOf: deviceURL) == current else { throw RegionFailure("복구 검증 실패") }
                } catch {
                    throw RegionFailure("쓰기와 복구가 모두 실패했습니다. 재시도나 재부팅 전에 백업을 보관하고 복구가 필요합니다. 백업: \(backup.lastPathComponent)")
                }
                throw RegionFailure("쓰기 검증에 실패해 직전 파일로 복구했습니다. 다시 읽은 뒤 확인하세요.")
            }
        }
    }

    func exportOriginal(expected: RegionSnapshot) throws -> Data {
        try original(for: expected.document).data
    }
}
