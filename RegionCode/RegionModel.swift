// SPDX-License-Identifier: GPL-3.0-only
// Region-only UI connected directly to GestaltX's original file store.
import Foundation
import SwiftUI
import Combine

struct SharedBackup: Identifiable {
    let id = UUID()
    let url: URL
}

@MainActor
final class RegionModel: ObservableObject {
    @Published private(set) var snapshot: DocumentSnapshot?
    @Published private(set) var busy = false
    @Published private(set) var needsRestart = false
    @Published var regionCodeID = "keep"
    @Published var message: String?
    @Published var sharedBackup: SharedBackup?
    private let files: GestaltFileStore
    private let deviceID: String
    private var didAutoRead = false

    var currentCode: String? { snapshot?.document.extra[GestaltKeys.regionCode] as? String }
    var originalCode: String? { snapshot?.originalValue(for: GestaltKeys.regionCode) as? String }
    var selectedRegion: RegionPreset? { RegionPreset.all.first { $0.id == regionCodeID } }
    var selectedCode: String? { regionCodeID == "keep" ? currentCode : selectedRegion?.code }

    init() {
        let defaults = UserDefaults.standard
        let deviceID = defaults.string(forKey: "RegionCode.installationID") ?? UUID().uuidString
        defaults.set(deviceID, forKey: "RegionCode.installationID")
        self.deviceID = deviceID
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Backups", isDirectory: true)
        files = GestaltFileStore(deviceURL: URL(fileURLWithPath: GestaltKeys.devicePath), backupDirectory: directory,
                                deviceID: deviceID, acquire: {
            #if targetEnvironment(simulator)
            throw GestaltFailure("Device access is unavailable in the Simulator. Open a plist to explore GestaltX.")
            #else
            guard let signedGroup = GXEntitlementsReader.usableAppGroup() else {
                throw GestaltFailure("The signed app has no usable App Group. Enable its App Group capability and sign it again.")
            }
            let handle = worse_query((GestaltKeys.devicePath as NSString).deletingLastPathComponent,
                                     signedGroup, false, false)
            guard handle >= 0 else {
                if handle == -1 { throw GestaltFailure("The signed app has no usable App Group. Enable its App Group capability and sign it again.") }
                throw GestaltFailure("MobileGestalt access was denied. Check the OS version and App Group signing.")
            }
            return handle
            #endif
        }, release: { worse_query_release($0) }, eventSink: { text in
            NotificationCenter.default.post(name: Notification.Name("GestaltX.worse_query.log"), object: nil,
                                            userInfo: ["message": text])
        })
    }

    init(files: GestaltFileStore, deviceID: String) {
        self.files = files
        self.deviceID = deviceID
    }

    func autoRead() async {
        guard !didAutoRead else { return }
        didAutoRead = true
        if snapshot != nil { return }
        await read(showErrorAlert: false)
    }

    func read(showErrorAlert: Bool = true) async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        do {
            snapshot = try await files.loadDevice()
            regionCodeID = "keep"
        } catch {
            snapshot = nil
            if showErrorAlert { message = error.localizedDescription }
        }
    }

    func apply(restoring: Bool) async {
        guard !busy, let before = snapshot else { return }
        busy = true
        defer { busy = false }
        do {
            var edited = before.document
            if restoring {
                edited.set(before.originalValue(for: GestaltKeys.regionCode), for: GestaltKeys.regionCode)
            } else {
                guard let preset = selectedRegion else { throw GestaltFailure("변경할 지역을 선택하세요.") }
                edited.applyRegion(salesRegion: nil, regionCode: preset)
            }
            guard !edited.matches(before.document) else {
                message = "이미 같은 지역 코드입니다. 변경하지 않았습니다."
                return
            }
            snapshot = try await files.commit(edited, expected: before)
            regionCodeID = "keep"
            needsRestart = true
            message = "지역 코드를 저장하고 다시 읽어 검증했습니다. 기기를 직접 재부팅하세요."
        } catch {
            snapshot = nil
            message = error.localizedDescription
        }
    }

    func exportOriginal() async {
        guard !busy, snapshot != nil else { return }
        busy = true
        defer { busy = false }
        do {
            let backups = try await files.backups().sorted { $0.date < $1.date }
            guard let original = backups.first(where: { $0.source == .device && $0.deviceID == deviceID }) else {
                throw GestaltFailure("내보낼 최초 백업이 없습니다.")
            }
            let data = try await files.backupData(original)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("Initial-MobileGestalt.plist")
            try data.write(to: url, options: .atomic)
            sharedBackup = SharedBackup(url: url)
        } catch { message = error.localizedDescription }
    }
}
