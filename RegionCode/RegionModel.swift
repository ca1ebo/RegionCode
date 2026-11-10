// SPDX-License-Identifier: GPL-3.0-only
import Foundation
import SwiftUI
import Combine

struct SharedBackup: Identifiable {
    let id = UUID()
    let url: URL
}

@MainActor
final class RegionModel: ObservableObject {
    @Published private(set) var snapshot: RegionSnapshot?
    @Published private(set) var busy = false
    @Published private(set) var needsRestart = false
    @Published var selected = Region.unitedStates
    @Published var message: String?
    @Published var sharedBackup: SharedBackup?
    private let store: RegionStore

    init() {
        let defaults = UserDefaults.standard
        let deviceID = UIDevice.current.identifierForVendor?.uuidString
            ?? defaults.string(forKey: "RegionCode.installationID") ?? UUID().uuidString
        defaults.set(deviceID, forKey: "RegionCode.installationID")
        let backups = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Backups", isDirectory: true)
        store = RegionStore(deviceURL: URL(fileURLWithPath: RegionDocument.devicePath),
                            backupDirectory: backups, deviceID: deviceID, acquire: {
            #if targetEnvironment(simulator)
            throw RegionFailure("시뮬레이터에서는 기기 설정에 접근할 수 없습니다.")
            #else
            guard ProcessInfo.processInfo.operatingSystemVersion.majorVersion == 27 else {
                throw RegionFailure("기기 설정 변경은 iOS 27.x에서만 지원합니다.")
            }
            guard let group = GXEntitlementsReader.usableAppGroup(),
                  let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) else {
                throw RegionFailure("실행 환경의 App Group 권한을 확인할 수 없습니다. LiveContainer 자체의 App Group 권한과 설치 상태를 확인하세요.")
            }
            let directory = (RegionDocument.devicePath as NSString).deletingLastPathComponent
            let handle = try AppGroupAccess.acquire(in: container, target: URL(fileURLWithPath: directory), run: {
                worse_query(directory, group, false, false)
            }, release: { worse_query_release($0) })
            guard handle >= 0 else {
                throw RegionFailure("MobileGestalt 접근이 거부되었습니다 (코드 \(handle)). App Group 서명과 OS 빌드를 확인하세요.")
            }
            return handle
            #endif
        }, release: { worse_query_release($0) })
    }

    func read() async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        do {
            let loaded = try await store.read()
            snapshot = loaded
            if let code = loaded.document.code, let current = Region(rawValue: code) { selected = current }
        } catch {
            snapshot = nil
            message = error.localizedDescription
        }
    }

    func apply(restoring: Bool) async {
        guard !busy, let before = snapshot else { return }
        busy = true
        defer { busy = false }
        do {
            let saved = try await store.apply(restoring ? nil : selected, expected: before)
            let changed = before.document.code != saved.document.code
            snapshot = saved
            if let code = saved.document.code, let current = Region(rawValue: code) { selected = current }
            needsRestart = needsRestart || changed
            message = changed ? "지역 코드를 저장하고 다시 읽어 검증했습니다. 기기를 직접 재부팅하세요."
                              : "이미 같은 지역 코드입니다. 변경하지 않았습니다."
        } catch {
            snapshot = nil
            message = error.localizedDescription
        }
    }

    func exportOriginal() async {
        guard !busy, let snapshot else { return }
        busy = true
        defer { busy = false }
        do {
            let data = try await store.exportOriginal(expected: snapshot)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("Initial-MobileGestalt.plist")
            try data.write(to: url, options: .atomic)
            sharedBackup = SharedBackup(url: url)
        } catch { message = error.localizedDescription }
    }
}
