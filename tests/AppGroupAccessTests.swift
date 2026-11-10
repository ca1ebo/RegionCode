import Foundation

struct Failure: Error { let message: String }
func check(_ condition: Bool, _ message: String) throws {
    if !condition { throw Failure(message: message) }
}

@main struct AppGroupAccessTests {
    static func main() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: root) }
        let target = root.appendingPathComponent("system")
        try fm.createDirectory(at: target, withIntermediateDirectories: true)
        let systemBytes = Data("system fixture stays untouched".utf8)
        try systemBytes.write(to: target.appendingPathComponent("MobileGestalt.plist"))

        for scenario in ["success", "negative", "throw", "crash", "concurrent", "foreign", "nested", "absent"] {
            let group = root.appendingPathComponent(scenario)
            let library = group.appendingPathComponent("Library")
            let caches = library.appendingPathComponent("Caches")
            let backup = library.appendingPathComponent(".RegionCode-Caches-backup")
            try fm.createDirectory(at: caches, withIntermediateDirectories: true)
            let original = Data("original host cache".utf8)
            if scenario == "absent" { try fm.removeItem(at: caches) }
            else { try original.write(to: caches.appendingPathComponent("host.data")) }
            if scenario == "crash" {
                try fm.moveItem(at: caches, to: backup)
                try fm.createSymbolicLink(at: caches, withDestinationURL: target)
            }
            var releases: [Int64] = []
            var failed = false
            do {
                let handle = try AppGroupAccess.acquire(in: group, target: target, run: {
                    if scenario == "nested" {
                        var rejected = false
                        do { _ = try AppGroupAccess.acquire(in: group, target: target, run: { fatalError("Lock failed") }, release: { _ in }) }
                        catch { rejected = true }
                        try check(rejected, "A second operation must not enter the same group")
                    }
                    try check(fm.fileExists(atPath: backup.path), "Save host cache before original access")
                    if scenario == "throw" { throw Failure(message: "Injected access failure") }
                    try fm.createSymbolicLink(at: caches, withDestinationURL: scenario == "foreign" ? root : target)
                    if scenario == "foreign" { return 44 }
                    try check(try Data(contentsOf: caches.appendingPathComponent("MobileGestalt.plist")) == systemBytes, "Original access target")
                    // Simulate unchanged worse_query cleanup.
                    try fm.removeItem(at: caches)
                    try fm.createDirectory(at: caches, withIntermediateDirectories: false)
                    if scenario == "concurrent" { try Data("new host cache".utf8).write(to: caches.appendingPathComponent("new.data")) }
                    return scenario == "negative" ? -5 : 44
                }, release: { releases.append($0) })
                try check(handle == (scenario == "negative" ? -5 : 44), "Retain original handle result")
            } catch { failed = true }
            try check(failed == ["throw", "foreign", "concurrent"].contains(scenario), "Expected failure: \(scenario)")
            try check(releases == (["foreign", "concurrent"].contains(scenario) ? [44] : []), "Release acquired token if cache restoration prevents returning it")
            if scenario == "foreign" {
                try check(try Data(contentsOf: backup.appendingPathComponent("host.data")) == original, "Keep original cache on an unrecognized link")
                try check(try fm.destinationOfSymbolicLink(atPath: caches.path) == root.path, "Never remove an unrelated symlink")
            } else {
                try check(!fm.fileExists(atPath: backup.path), "Original cache restored after completion or recovery")
                if scenario != "absent" { try check(try Data(contentsOf: caches.appendingPathComponent("host.data")) == original, "Host cache bytes preserved") }
            }
            if scenario == "concurrent" {
                let preserved = try fm.contentsOfDirectory(at: library, includingPropertiesForKeys: nil).first { $0.lastPathComponent.hasPrefix(".RegionCode-concurrent-") }!
                try check(try Data(contentsOf: preserved.appendingPathComponent("new.data")) == Data("new host cache".utf8), "Preserve concurrent cache writes without overwriting originals")
            }
            try check(try Data(contentsOf: target.appendingPathComponent("MobileGestalt.plist")) == systemBytes, "Cache cleanup must not follow symlinks")
        }
        print("PASS: host cache preservation, access failure, token release, crash recovery, concurrent writes, foreign symlinks and access locking")
    }
}
