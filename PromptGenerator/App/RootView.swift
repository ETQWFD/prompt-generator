//
//  RootView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI

enum RootTab: Hashable {
    case generate
    case optimize
    case image
    case tools
    case profile
}

struct RootView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var toast: ToastCenter
    @EnvironmentObject private var updateChecker: UpdateChecker

    @State private var selection: RootTab = .generate

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack {
                GenerateView()
            }
            .tabItem {
                Label("生成", systemImage: "sparkles")
            }
            .tag(RootTab.generate)

            NavigationStack {
                OptimizeView()
            }
            .tabItem {
                Label("优化", systemImage: "wand.and.stars")
            }
            .tag(RootTab.optimize)

            NavigationStack {
                ImageScanView()
            }
            .tabItem {
                Label("图片", systemImage: "photo.badge.magnifyingglass")
            }
            .tag(RootTab.image)

            NavigationStack {
                ToolsView()
            }
            .tabItem {
                Label("工具", systemImage: "square.grid.2x2")
            }
            .tag(RootTab.tools)

            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("我的", systemImage: "person.crop.circle")
            }
            .tag(RootTab.profile)
        }
        .tint(Brand.accent)
        .overlay(alignment: .top) {
            if toast.isVisible {
                ToastView(message: toast.message, systemImage: toast.systemImage)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(2)
            }
        }
        .alert(item: $updateChecker.availableRelease) { release in
            Alert(
                title: Text("发现新版本 v\(release.version)"),
                message: Text(updateMessage(for: release)),
                primaryButton: .default(Text("前往下载")) {
                    Platform.open(release.preferredURL)
                },
                secondaryButton: .cancel(Text("稍后"))
            )
        }
        .task {
            await updateChecker.autoCheckIfNeeded(enabled: settings.autoCheckUpdates)
        }
    }

    private func updateMessage(for release: UpdateRelease) -> String {
        let notes = release.body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !notes.isEmpty else {
            return "检测到新版本 v\(release.version)，建议更新以获得更稳定的体验。"
        }
        return "\(release.name)\n\n\(String(notes.prefix(280)))\n\n是否前往下载？"
    }
}
