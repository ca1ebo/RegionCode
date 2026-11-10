// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 huamidev
// RegionCode: original regional controls and supporting views, with other entry points removed.
import SwiftUI

struct SharedFile: Identifiable { let id = UUID(); let url: URL }

struct ContentView: View {
    @StateObject private var model = GestaltManager()
    @State private var sharesFile: SharedFile?
    @State private var showsChanges = false
    @State private var selectedTab = 0
    @State private var didStart = false
    @State private var didAutoRead = false
    @AppStorage("GestaltX.acceptedWelcome.v1") private var acceptedWelcome = false

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack { tools }
                .tabItem { Label(L("Tools"), systemImage: "square.grid.2x2") }.tag(0)
            NavigationStack { BackupsView(share: { sharesFile = SharedFile(url: $0) }) }
                .tabItem { Label(L("Backups"), systemImage: "clock.arrow.circlepath") }.tag(2)
            NavigationStack { AboutView() }
                .tabItem { Label(L("About"), systemImage: "info.circle") }.tag(3)
        }
        .environmentObject(model)
        .tint(.blue)
        .sheet(isPresented: Binding(get: { !acceptedWelcome }, set: { _ in })) {
            WelcomeView { acceptedWelcome = true }
        }
        .sheet(item: $sharesFile) { ShareSheet(url: $0.url) }
        .sheet(isPresented: $showsChanges) { ChangeReviewView().environmentObject(model) }
        .alert("RegionCode", isPresented: Binding(get: { model.message != nil && !showsChanges }, set: { if !$0 { model.message = nil } })) {
            Button(L("OK"), role: .cancel) { model.message = nil }
        } message: { Text(model.message ?? "") }
        .onChange(of: acceptedWelcome) { _, accepted in
            if accepted { Task { await autoRead() } }
        }
        .task {
            guard !didStart else { return }
            didStart = true
            await model.reloadBackups()
            if acceptedWelcome { await autoRead() }
        }
    }

    private func autoRead() async {
        guard !didAutoRead else { return }
        didAutoRead = true
        if model.hasDocument { return }
        await model.connect(showErrorAlert: false)
    }

    private var tools: some View {
        Form {
            Section(L("Device")) {
                LabeledContent(L("Model"), value: model.hasDocument ? model.displayedName : UIDevice.current.model)
                LabeledContent("iOS", value: "\(UIDevice.current.systemVersion) (\(VersionSupport.label))")
                LabeledContent(L("Status"), value: L(model.hasDocument ? (model.sourceIsDevice ? "Connected" : "Local File") : (model.isBusy ? "Reading…" : "Not Loaded")))
                if let document = model.working {
                    LabeledContent("CacheExtra", value: String(document.extra.count))
                }
            }
            Section {
                Button { Task { await model.connect() } } label: {
                    Label(L(model.isBusy ? "Reading…" : model.hasDocument ? "Read Again" : "Read MobileGestalt"), systemImage: "arrow.clockwise")
                }.disabled(model.isBusy || model.changeCount > 0)
            }
            Group {
            Section {
                Picker(L("Region Code"), selection: $model.regionCodeID) {
                    ForEach(RegionPreset.all) { Text(L($0.title)).tag($0.id) }
                }
                if model.regionCodeID != "keep" { Text(L("A device restart may be required.")).font(.caption).foregroundStyle(.secondary) }
            } footer: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(L("Usually, changing the region code is enough. There is no need to change Sales Region."))
                    Text(L("* If you previously changed Sales Region, restore your device's original sales region and apply it first."))
                }
            }
            Section {
                Picker(L("Sales Region"), selection: $model.regionID) {
                    ForEach(RegionPreset.all) { Text(L($0.title)).tag($0.id) }
                }
                if model.regionID != "keep" { Text(L("Restart the device after changing the region.")).font(.caption).foregroundStyle(.secondary) }
            } footer: {
                Text(L("Changing the sales-region suffix may cause verification tools to report a mismatch with factory information."))
            }
            }.disabled(!model.hasDocument || model.isBusy)
            Section(L("Actions")) {
                Button { showsChanges = true } label: {
                    HStack {
                        Label(L("Apply Changes"), systemImage: "checkmark")
                        Spacer()
                        if model.changeCount > 0 { Text(String(model.changeCount)).foregroundStyle(.secondary) }
                    }
                }.disabled(model.changeCount == 0 || model.isBusy)
                Button(L("Discard Changes"), role: .destructive) { model.clearStaged() }
                    .disabled(model.changeCount == 0 || model.isBusy)
                Button { Task { await model.backup() } } label: { Label(L("Create Backup"), systemImage: "externaldrive.badge.plus") }
                    .disabled(!model.hasDocument || model.isBusy)
                Button {
                    if let url = model.exportDocument() { sharesFile = SharedFile(url: url) }
                } label: { Label(L("Export Plist"), systemImage: "square.and.arrow.up") }
                    .disabled(!model.hasDocument || model.isBusy)
            }
            if model.needsRespring {
                Section { Label(L("Some changes require a device restart."), systemImage: "info.circle").font(.footnote).foregroundStyle(.secondary) }
            }
        }
        .navigationTitle("RegionCode")
        .toolbar { ToolbarItem(placement: .topBarTrailing) { if model.isBusy { ProgressView() } } }
    }
}

struct ChangeReviewView: View {
    var isSheet = true
    @EnvironmentObject private var model: GestaltManager
    @Environment(\.dismiss) private var dismiss
    @State private var asksApply = false
    var body: some View {
        Group {
            if isSheet { NavigationStack { contents } } else { contents }
        }
    }
    private var contents: some View {
        List {
            Section {
                Label(L(model.sourceIsDevice ? "Write to this device" : "Save local document"), systemImage: model.sourceIsDevice ? "iphone" : "doc.text")
                Text(L(model.sourceIsDevice ? "A backup is created before writing. The result is read back and compared." : "This edits the opened file in GestaltX. Export it to save a copy; the system file is not changed."))
                    .font(.footnote).foregroundStyle(.secondary)
            }
            if let message = model.message { Section { Text(message).font(.footnote).foregroundStyle(.red) } }
            ForEach(model.changeKeys, id: \.self) { key in
                Section {
                    Text(key).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                    valueRow("Before", value: model.snapshot?.document.extra[key])
                    valueRow("After", value: model.preview?.extra[key])
                    if let capability = Capability.all.first(where: { $0.keys.contains(key) }) {
                        Text(L(capability.effectHint)).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            ForEach(model.cacheDataChanges) { change in
                Section {
                    Text(verbatim: "CacheData · \(change.name)")
                        .font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                    valueRow("Before", value: NSNumber(value: change.before))
                    valueRow("After", value: NSNumber(value: change.after))
                }
            }
            Section {
                Button(L(model.sourceIsDevice ? "Apply to Device" : "Save Local Changes")) { asksApply = true }
                    .fontWeight(.semibold).disabled(model.changeCount == 0 || model.isBusy)
                Button(L("Discard Changes"), role: .destructive) { model.clearStaged(); dismiss() }.disabled(model.isBusy)
            }
        }
        .navigationTitle(L("Review Changes")).navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isSheet { ToolbarItem(placement: .cancellationAction) { Button(L("Done")) { dismiss() }.disabled(model.isBusy) } }
            ToolbarItem(placement: .topBarTrailing) { if model.isBusy { ProgressView() } }
        }
        .alert(L("Apply these changes?"), isPresented: $asksApply) {
            Button(L("Cancel"), role: .cancel) {}
            Button(L("Apply")) { Task { await model.apply(); if model.changeCount == 0 { dismiss() } } }
        } message: { Text(L(model.sourceIsDevice ? "Incorrect system values can affect device behavior. A verified backup will be kept. No respring is triggered automatically." : "The current local document will be backed up before saving your edits.")) }
    }
    private func valueRow(_ title: String, value: Any?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L(title)).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            Text(value.map { PlistValueKind.detect($0).text(for: $0) } ?? L("Not present"))
                .font(.system(.caption, design: .monospaced)).lineLimit(6).textSelection(.enabled)
        }
    }
}

struct BackupsView: View {
    let share: (URL) -> Void
    @EnvironmentObject private var model: GestaltManager
    @State private var restores: BackupRecord?
    @State private var deletes: BackupRecord?
    var body: some View {
        List {
            Section {
                Button { Task { await model.backup() } } label: { Label(L("Create Backup"), systemImage: "plus.circle.fill") }
                    .disabled(!model.hasDocument || model.isBusy)
            } footer: {
                if model.changeCount > 0 {
                    Text(L("Save or discard your current changes before opening another plist."))
                }
            }
            if model.backups.isEmpty {
                ContentUnavailableView(L("No Backups"), systemImage: "externaldrive.badge.timemachine", description: Text(L("A backup is created before each write.")))
            }
            ForEach(model.backups) { record in
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: record.source == .device ? "iphone" : "doc.text").foregroundStyle(Color.gestaltAccent)
                            Text(L(record.reason)).fontWeight(.medium)
                            Spacer()
                        }
                        Text(record.date, format: .dateTime.year().month().day().hour().minute().second()).font(.subheadline)
                        Text(L(record.source == .device ? "Device Backup" : "Local File Backup") + " · " + ByteCountFormatter.string(fromByteCount: Int64(record.byteCount), countStyle: .file))
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button(L("Export")) { Task { if let url = await model.exportBackup(record) { share(url) } } }
                            Spacer()
                            Button(L("Restore")) { restores = record }
                                .disabled(model.changeCount > 0 || !model.hasDocument || (model.sourceIsDevice && record.source != .device))
                        }.font(.subheadline).buttonStyle(.borderless).padding(.top, 6)
                    }.padding(.vertical, 6)
                }.swipeActions(allowsFullSwipe: false) { Button(L("Delete")) { deletes = record }.tint(.red) }
            }
        }
        .navigationTitle(L("Backups")).disabled(model.isBusy)
        .task { await model.reloadBackups() }
        .refreshable { await model.reloadBackups() }
        .alert(L("Restore this backup?"), isPresented: Binding(get: { restores != nil }, set: { if !$0 { restores = nil } })) {
            Button(L("Cancel"), role: .cancel) { restores = nil }
            Button(L("Restore")) { if let record = restores { Task { await model.restore(record) } }; restores = nil }
                .disabled(model.isBusy || model.changeCount > 0)
        } message: { Text(L("The current document is backed up first. Device restores are verified after writing.")) }
        .alert(L("Delete this backup?"), isPresented: Binding(get: { deletes != nil }, set: { if !$0 { deletes = nil } })) {
            Button(L("Cancel"), role: .cancel) { deletes = nil }
            Button(L("Delete"), role: .destructive) { if let record = deletes { Task { await model.deleteBackup(record) } }; deletes = nil }
        } message: { Text(L("This removes the local backup permanently. It does not change the device file.")) }
    }
}

struct BrandMark: View {
    var size: CGFloat = 44
    var body: some View {
        Image("AppMark").resizable().frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)).accessibilityHidden(true)
    }
}
extension Color { static let gestaltAccent = Color.blue }
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController { UIActivityViewController(activityItems: [url], applicationActivities: nil) }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
