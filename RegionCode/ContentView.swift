// SPDX-License-Identifier: GPL-3.0-only
import SwiftUI

struct ContentView: View {
    @StateObject private var model = RegionModel()
    @State private var confirmsApply = false
    @State private var restoresOriginal = false
    @State private var showsLicense = false

    private func display(_ code: String?) -> String {
        guard let code else { return "필드 없음" }
        return Region(rawValue: code).map { "\($0.title) (\(code))" } ?? code
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("기기") {
                    LabeledContent("iOS", value: UIDevice.current.systemVersion)
                    LabeledContent("상태", value: model.busy ? "처리 중…" : model.snapshot == nil ? "읽기 필요" : "읽기 완료")
                    if let snapshot = model.snapshot {
                        LabeledContent("현재 지역 코드", value: display(snapshot.document.code))
                        LabeledContent("최초 기록 코드", value: display(snapshot.originalCode))
                    }
                    Button("기기 설정 다시 읽기") { Task { await model.read() } }
                }

                Section {
                    Picker("변경할 지역", selection: $model.selected) {
                        ForEach(Region.allCases) { region in
                            Text("\(region.title) (\(region.rawValue))").tag(region)
                        }
                    }
                    .disabled(model.snapshot == nil)
                    if let snapshot = model.snapshot {
                        LabeledContent("변경 전", value: display(snapshot.document.code))
                        LabeledContent("변경 후", value: display(model.selected.rawValue))
                    }
                    Button("지역 코드 적용") {
                        restoresOriginal = false
                        confirmsApply = true
                    }
                    .disabled(model.snapshot == nil || model.snapshot?.document.code == model.selected.rawValue)
                } header: {
                    Text("지역 코드")
                } footer: {
                    Text("판매 지역과 다른 기능 설정은 유지합니다. 적용 전 자동 백업하며, 저장 결과를 다시 읽어 확인합니다. 서비스 활성화 여부는 기기·계정·Apple 정책에 따라 달라집니다.")
                }

                Section {
                    Button("최초 기록 코드로 복원") {
                        restoresOriginal = true
                        confirmsApply = true
                    }
                    .disabled(model.snapshot == nil || model.snapshot?.document.code == model.snapshot?.originalCode)
                    Button("최초 백업 내보내기") { Task { await model.exportOriginal() } }
                        .disabled(model.snapshot == nil)
                } header: {
                    Text("복원과 백업")
                } footer: {
                    Text("최초 기록은 이 앱에서 처음 읽었을 때의 값입니다. 공장 출하 값으로 추정하지 않습니다. 앱을 삭제하면 백업도 삭제되므로 먼저 파일 앱에 내보내세요. 전체 백업에는 기기 식별 정보가 포함될 수 있습니다.")
                }

                if model.needsRestart {
                    Section {
                        Label("변경을 반영하려면 기기를 직접 재부팅하세요.", systemImage: "arrow.clockwise")
                    }
                }

                Section {
                    Text("iOS 27.x에서 사용합니다. LiveContainer에서는 호스트의 App Group을 사용하며 기존 캐시를 보관·복원합니다. 다른 내부 앱을 닫고 실행하세요.")
                        .font(.footnote).foregroundStyle(.secondary)
                    Button("오픈소스 라이선스") { showsLicense = true }
                    Text("RegionCode 1.0.1 · LiveContainer (3)").font(.caption).foregroundStyle(.secondary)
                }
            }
            .disabled(model.busy)
            .navigationTitle("RegionCode")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if model.busy { ProgressView().accessibilityLabel("처리 중") }
                }
            }
            .alert("알림", isPresented: Binding(get: { model.message != nil }, set: { if !$0 { model.message = nil } })) {
                Button("확인", role: .cancel) { model.message = nil }
            } message: { Text(model.message ?? "") }
            .alert(restoresOriginal ? "최초 기록 코드로 복원할까요?" : "지역 코드를 적용할까요?", isPresented: $confirmsApply) {
                Button("취소", role: .cancel) {}
                Button("적용") { Task { await model.apply(restoring: restoresOriginal) } }
            } message: {
                if let snapshot = model.snapshot {
                    Text("\(display(snapshot.document.code)) → \(display(restoresOriginal ? snapshot.originalCode : model.selected.rawValue))\n시스템 파일을 변경합니다. 백업 후 적용하며, 기기 재부팅이 필요합니다.")
                }
            }
            .sheet(item: $model.sharedBackup) { ShareSheet(url: $0.url) }
            .sheet(isPresented: $showsLicense) { LicenseView() }
        }
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

private struct LicenseView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("GestaltX: huamidev, GPL-3.0-only\nworse_query: Taj C (forcequitOS), GPL-3.0-or-later\nRegionCode: 지역 코드만 변경하도록 수정한 파생 앱 (2026-11-10)")
                    Link("GestaltX 원본", destination: URL(string: "https://github.com/huamidev/GestaltX")!)
                    Link("worse_query 원본", destination: URL(string: "https://github.com/forcequitOS/worse_query")!)
                    Text(licenseText).font(.caption).textSelection(.enabled)
                }.frame(maxWidth: .infinity, alignment: .leading).padding()
            }
            .navigationTitle("라이선스")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("닫기") { dismiss() } } }
        }
    }

    private var licenseText: String {
        guard let url = Bundle.main.url(forResource: "LICENSE", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return "소스 패키지의 LICENSE 파일을 확인하세요." }
        return text
    }
}
