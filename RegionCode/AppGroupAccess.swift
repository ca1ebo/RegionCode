// SPDX-License-Identifier: GPL-3.0-only
import Foundation
import Darwin

enum AppGroupAccess {
    private static let backupName = ".RegionCode-Caches-backup"

    // worse_query replaces Library/Caches. Preserve it outside that path, including after a crash.
    static func acquire(in group: URL, target: URL, run: () throws -> Int64,
                        release: (Int64) -> Void) throws -> Int64 {
        let files = FileManager.default
        let library = group.appendingPathComponent("Library", isDirectory: true)
        try files.createDirectory(at: library, withIntermediateDirectories: true)
        guard try kind(library) == S_IFDIR else { throw failure("App Group의 Library 경로가 폴더가 아닙니다.") }
        let lock = open(library.appendingPathComponent(".RegionCode-access.lock").path,
                        O_CREAT | O_RDWR | O_NOFOLLOW | O_CLOEXEC, S_IRUSR | S_IWUSR)
        guard lock >= 0 else { throw failure("App Group 접근 잠금을 만들 수 없습니다.") }
        defer { close(lock) }
        guard flock(lock, LOCK_EX | LOCK_NB) == 0 else { throw failure("다른 RegionCode 작업이 실행 중입니다.") }
        defer { flock(lock, LOCK_UN) }

        let caches = library.appendingPathComponent("Caches", isDirectory: true)
        let backup = library.appendingPathComponent(backupName, isDirectory: true)
        try restore(caches: caches, backup: backup, target: target)
        switch try kind(caches) {
        case S_IFDIR:
            try files.moveItem(at: caches, to: backup)
        case nil:
            try files.createDirectory(at: backup, withIntermediateDirectories: false)
        default:
            throw failure("App Group의 Caches 경로가 일반 폴더가 아니어서 중단했습니다.")
        }

        let handle: Int64
        do { handle = try run() }
        catch {
            let accessError = error
            do { try restore(caches: caches, backup: backup, target: target) }
            catch { throw failure("\(accessError.localizedDescription)\n캐시 복원도 실패했습니다: \(error.localizedDescription)") }
            throw accessError
        }
        do { try restore(caches: caches, backup: backup, target: target) }
        catch {
            if handle >= 0 { release(handle) }
            throw error
        }
        return handle
    }

    private static func restore(caches: URL, backup: URL, target: URL) throws {
        guard let savedKind = try kind(backup) else { return }
        guard savedKind == S_IFDIR else { throw failure("보관된 캐시가 일반 폴더가 아니어서 중단했습니다.") }
        let files = FileManager.default
        var concurrent: URL?
        switch try kind(caches) {
        case S_IFLNK:
            let destination = try files.destinationOfSymbolicLink(atPath: caches.path)
            guard destination == target.path else { throw failure("다른 작업의 캐시 링크가 있어 중단했습니다. 기존 캐시는 보관되어 있습니다.") }
            try files.removeItem(at: caches)
        case S_IFDIR:
            if try files.contentsOfDirectory(atPath: caches.path).isEmpty {
                guard rmdir(caches.path) == 0 else { throw failure("캐시 폴더가 사용 중입니다. 다른 앱을 닫고 다시 시도하세요.") }
            } else {
                // Preserve concurrent writes too; never recursively delete a host's cache.
                let preserved = caches.deletingLastPathComponent().appendingPathComponent(".RegionCode-concurrent-\(UUID().uuidString)")
                try files.moveItem(at: caches, to: preserved)
                concurrent = preserved
            }
        case nil: break
        default: throw failure("예상하지 못한 캐시 경로가 있어 중단했습니다. 기존 캐시는 보관되어 있습니다.")
        }
        try files.moveItem(at: backup, to: caches)
        if let concurrent {
            throw failure("접근 중 다른 앱이 캐시를 사용해 중단했습니다. 기존 캐시를 복원했고 새 캐시는 \(concurrent.lastPathComponent)에 보관했습니다. 다른 앱을 닫고 다시 시도하세요.")
        }
    }

    private static func kind(_ url: URL) throws -> mode_t? {
        var attributes = stat()
        if lstat(url.path, &attributes) == 0 { return attributes.st_mode & S_IFMT }
        if errno == ENOENT { return nil }
        throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
    }
    private static func failure(_ message: String) -> NSError {
        NSError(domain: "RegionCode.AppGroup", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
