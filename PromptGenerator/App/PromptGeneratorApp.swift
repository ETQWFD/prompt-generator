//
//  PromptGeneratorApp.swift
//  提示语生成器 (Prompt Generator)
//
//  MIT License · Copyright (c) 2026 龙腾OS (ETQWFD)
//

import SwiftUI

@main
@MainActor
struct PromptGeneratorApp: App {
    @StateObject private var settings = SettingsStore()
    @StateObject private var history = HistoryStore()
    @StateObject private var toast = ToastCenter()
    @StateObject private var updateChecker = UpdateChecker()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(history)
                .environmentObject(toast)
                .environmentObject(updateChecker)
                .tint(Brand.accent)
                .preferredColorScheme(settings.preferredColorScheme)
        }
    }
}
