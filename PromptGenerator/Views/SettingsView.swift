//
//  SettingsView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI
import Foundation

struct SettingsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var toast: ToastCenter
    @EnvironmentObject private var updateChecker: UpdateChecker

    @State private var apiKeyDraft: String = ""
    @State private var revealKey = false
    @State private var isTesting = false
    @State private var isChecking = false
    @State private var showClearHistory = false
    @State private var showClearKey = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false

    var body: some View {
        Form {
            apiSection
            appearanceSection
            dataSection
            updateSection
            aboutSection
        }
        .formStyle(.grouped)
        .hideScrollBackground()
        .background(AppBackground())
        .navigationTitle("设置")
        .compactNavigationTitle()
        .onAppear {
            if apiKeyDraft.isEmpty { apiKeyDraft = settings.apiKey }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("好", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        .confirmationDialog("移除已保存的 API Key？", isPresented: $showClearKey, titleVisibility: .visible) {
            Button("移除", role: .destructive) {
                settings.deleteAPIKey()
                apiKeyDraft = ""
                toast.show("API Key 已移除")
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("移除后，AI 相关功能将无法使用，直到重新填写。")
        }
        .confirmationDialog("清除全部历史记录？", isPresented: $showClearHistory, titleVisibility: .visible) {
            Button("清除", role: .destructive) {
                history.clearAll()
                toast.show("历史记录已清空")
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("共 \(history.records.count) 条记录，清除后无法恢复。")
        }
    }

    // MARK: - API

    private var apiSection: some View {
        Section {
            HStack {
                Group {
                    if revealKey {
                        TextField("填写火山方舟 API Key", text: $apiKeyDraft)
                    } else {
                        SecureField("填写火山方舟 API Key", text: $apiKeyDraft)
                    }
                }
                .disableAutoCapitalization()

                Button {
                    revealKey.toggle()
                } label: {
                    Image(systemName: revealKey ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(revealKey ? "隐藏 API Key" : "显示 API Key")
            }

            HStack {
                Button {
                    saveKey()
                } label: {
                    Label("保存 API Key", systemImage: "key.fill")
                }
                .disabled(apiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Spacer()

                Button {
                    testConnection()
                } label: {
                    HStack(spacing: 6) {
                        if isTesting { ProgressView().controlSize(.small) }
                        Text(isTesting ? "验证中…" : "验证连接")
                    }
                }
                .disabled(isTesting || apiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            HStack {
                Text("Base URL")
                    .foregroundStyle(.secondary)
                Spacer()
                TextField("https://ark.cn-beijing.volces.com/api/v3/chat/completions", text: $settings.baseURL)
                    .multilineTextAlignment(.trailing)
                    .disableAutoCapitalization()
                    .font(.caption)
            }

            Button("恢复默认地址") {
                settings.resetBaseURL()
            }
            .font(.caption)

            Picker("默认模型", selection: $settings.modelID) {
                ForEach(AIModel.presets) { model in
                    Text(model.name).tag(model.id)
                }
            }

            if let preset = AIModel.presets.first(where: { $0.id == settings.modelID }) {
                Text(preset.detail)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            HStack {
                Text("自定义模型 / 接入点")
                    .foregroundStyle(.secondary)
                Spacer()
                TextField("可选，例如 ep-2026xxxx", text: $settings.customModelID)
                    .multilineTextAlignment(.trailing)
                    .disableAutoCapitalization()
                    .font(.caption)
            }

            Button(role: .destructive) {
                showClearKey = true
            } label: {
                Label("移除 API Key", systemImage: "trash")
            }
            .disabled(!settings.hasAPIKey)
        } header: {
            Text("火山方舟 API")
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                Text("API Key 仅保存在本机系统钥匙串（Keychain），不会写入配置文件，也不会上传到任何服务器。所有请求由 App 直接发送至你填写的接口地址。")
                Link(destination: URL(string: "https://console.volcengine.com/ark") ?? URL(fileURLWithPath: "/")) {
                    Text("前往火山方舟控制台获取 API Key →")
                }
            }
            .font(.caption)
        }
    }

    // MARK: - 外观

    private var appearanceSection: some View {
        Section {
            Picker("外观", selection: $settings.appearance) {
                ForEach(AppAppearance.allCases) { appearance in
                    Text(appearance.title).tag(appearance)
                }
            }
            .pickerStyle(.segmented)
        } header: {
            Text("外观")
        } footer: {
            Text("默认跟随系统，自动适配浅色与深色模式。")
        }
    }

    // MARK: - 数据

    private var dataSection: some View {
        Section {
            Button(role: .destructive) {
                showClearHistory = true
            } label: {
                HStack {
                    Label("清除全部历史记录", systemImage: "clock.arrow.circlepath")
                    Spacer()
                    Text("\(history.records.count) 条")
                        .foregroundStyle(.secondary)
                }
            }
            .disabled(history.records.isEmpty)

            Button {
                URLCache.shared.removeAllCachedResponses()
                toast.show("网络缓存已清除")
            } label: {
                Label("清除网络缓存", systemImage: "network")
            }
        } header: {
            Text("数据")
        } footer: {
            Text("历史记录以 JSON 形式保存在本机 Application Support 目录，最多保留 1,200 条，收藏记录不会被自动清理。")
        }
    }

    // MARK: - 更新

    private var updateSection: some View {
        Section {
            Toggle(isOn: $settings.autoCheckUpdates) {
                Label("启动时自动检查更新", systemImage: "arrow.triangle.2.circlepath")
            }
            .tint(Brand.accent)

            Button {
                checkUpdates()
            } label: {
                HStack {
                    Label("立即检查更新", systemImage: "arrow.down.circle")
                    Spacer()
                    if isChecking || updateChecker.isChecking {
                        ProgressView().controlSize(.small)
                    }
                }
            }
            .disabled(isChecking)

            InfoRow(title: "当前版本", value: "\(updateChecker.currentVersion)（Build \(updateChecker.currentBuild)）")
        } header: {
            Text("更新")
        } footer: {
            Text("通过 GitHub Releases API 检查新版本，使用语义化版本（SemVer）比较；发现更新时会弹出系统原生提示。")
        }
    }

    // MARK: - 关于

    private var aboutSection: some View {
        Section {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Brand.gradient)
                        .frame(width: 44, height: 44)
                    Image(systemName: "sparkles")
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("提示语生成器")
                        .font(.subheadline.weight(.semibold))
                    Text("Prompt Generator · MIT License")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Link(destination: UpdateChecker.repositoryPage) {
                HStack {
                    Label("GitHub 开源仓库", systemImage: "link")
                    Spacer()
                    Text("ETQWFD/prompt-generator")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Link(destination: URL(string: "https://github.com/ETQWFD/prompt-generator/blob/main/LICENSE") ?? URL(fileURLWithPath: "/")) {
                HStack {
                    Label("MIT 开源协议", systemImage: "doc.text")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        } header: {
            Text("关于")
        } footer: {
            Text("本 App 不收集任何个人数据。提示语内容与历史记录全部保存在本机，仅在发起 AI 请求时发送给你配置的模型服务商。")
        }
    }

    // MARK: - 动作

    private func saveKey() {
        switch settings.updateAPIKey(apiKeyDraft) {
        case .success:
            apiKeyDraft = settings.apiKey
            toast.show("API Key 已安全保存到钥匙串")
        case .failure(let error):
            show(title: "保存失败", message: error.localizedDescription)
        }
    }

    private func testConnection() {
        let key = apiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else {
            show(title: "请先填写 API Key", message: "API Key 不能为空。")
            return
        }

        do {
            try KeychainStore.save(key)
            settings.apiKey = key
        } catch {
            show(title: "保存失败", message: error.localizedDescription)
            return
        }

        isTesting = true
        Task { @MainActor in
            do {
                let reply = try await DoubaoService.shared.verify(
                    apiKey: key,
                    baseURL: settings.resolvedBaseURL,
                    model: settings.resolvedModelID
                )
                isTesting = false
                toast.show("连接成功：\(reply.prefix(24))")
            } catch {
                isTesting = false
                show(title: "连接失败", message: error.localizedDescription)
            }
        }
    }

    private func checkUpdates() {
        guard !isChecking else { return }
        isChecking = true
        Task { @MainActor in
            let outcome = await updateChecker.checkManually()
            isChecking = false
            switch outcome {
            case .upToDate(let version):
                toast.show("已是最新版本 v\(version)")
            case .update(let release):
                toast.show("发现新版本 v\(release.version)")
            case .failure(let message):
                show(title: "检查更新失败", message: message)
            }
        }
    }

    private func show(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}
