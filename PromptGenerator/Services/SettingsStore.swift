//
//  SettingsStore.swift
//  提示语生成器 (Prompt Generator)
//
//  用户设置统一入口：API 配置、默认模型、外观、自动更新。
//

import Foundation
import SwiftUI

@MainActor
final class SettingsStore: ObservableObject {
    static let defaultBaseURL = "https://ark.cn-beijing.volces.com/api/v3/chat/completions"

    @Published var apiKey: String
    @Published var baseURL: String {
        didSet { defaults.set(baseURL, forKey: Keys.baseURL) }
    }
    @Published var modelID: String {
        didSet { defaults.set(modelID, forKey: Keys.modelID) }
    }
    @Published var customModelID: String {
        didSet { defaults.set(customModelID, forKey: Keys.customModelID) }
    }
    @Published var appearance: AppAppearance {
        didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) }
    }
    @Published var autoCheckUpdates: Bool {
        didSet { defaults.set(autoCheckUpdates, forKey: Keys.autoCheckUpdates) }
    }

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let baseURL = "settings.baseURL"
        static let modelID = "settings.modelID"
        static let customModelID = "settings.customModelID"
        static let appearance = "settings.appearance"
        static let autoCheckUpdates = "settings.autoCheckUpdates"
    }

    init() {
        apiKey = KeychainStore.read()
        baseURL = defaults.string(forKey: Keys.baseURL) ?? AppConfig.defaultBaseURL
        modelID = defaults.string(forKey: Keys.modelID) ?? AIModel.presets[0].id
        customModelID = defaults.string(forKey: Keys.customModelID) ?? ""
        appearance = AppAppearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        autoCheckUpdates = defaults.object(forKey: Keys.autoCheckUpdates) as? Bool ?? true
    }

    var resolvedModelID: String {
        let custom = customModelID.trimmingCharacters(in: .whitespacesAndNewlines)
        return custom.isEmpty ? modelID : custom
    }

    var resolvedBaseURL: String {
        let trimmed = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? AppConfig.defaultBaseURL : trimmed
    }

    var hasAPIKey: Bool {
        !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var preferredColorScheme: ColorScheme? {
        switch appearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    @discardableResult
    func updateAPIKey(_ value: String) -> Result<Void, Error> {
        do {
            try KeychainStore.save(value)
            apiKey = value.trimmingCharacters(in: .whitespacesAndNewlines)
            return .success(())
        } catch {
            return .failure(error)
        }
    }

    func deleteAPIKey() {
        KeychainStore.delete()
        apiKey = ""
    }

    func resetBaseURL() {
        baseURL = AppConfig.defaultBaseURL
    }
}
