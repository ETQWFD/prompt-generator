//
//  UpdateChecker.swift
//  提示语生成器 (Prompt Generator)
//
//  通过 GitHub Releases API 检查更新，版本号使用语义化版本（SemVer）比较。
//  仓库：https://github.com/ETQWFD/prompt-generator
//

import Foundation
import SwiftUI

private let updateRepositorySlug = "ETQWFD/prompt-generator"

enum UpdateCheckOutcome {
    case upToDate(current: String)
    case update(UpdateRelease)
    case failure(String)
}

@MainActor
final class UpdateChecker: ObservableObject {
    static let repository = updateRepositorySlug
    static let releasesAPI = URL(string: "https://api.github.com/repos/\(updateRepositorySlug)/releases/latest") ?? URL(fileURLWithPath: "/")
    static let releasesPage = URL(string: "https://github.com/\(updateRepositorySlug)/releases") ?? URL(fileURLWithPath: "/")
    static let repositoryPage = URL(string: "https://github.com/\(updateRepositorySlug)") ?? URL(fileURLWithPath: "/")

    @Published var availableRelease: UpdateRelease?
    @Published var isChecking = false
    @Published var lastErrorMessage: String?

    private let defaults = UserDefaults.standard
    private let lastCheckKey = "update.lastCheckDate"

    var currentVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
    }

    var currentBuild: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }

    /// 启动时自动检查：开启开关且距上次检查超过 24 小时才发起请求。
    func autoCheckIfNeeded(enabled: Bool) async {
        guard enabled else { return }
        if let last = defaults.object(forKey: lastCheckKey) as? Date,
           Date().timeIntervalSince(last) < 24 * 60 * 60 {
            return
        }
        let outcome = await performCheck()
        if case .update(let release) = outcome {
            availableRelease = release
        }
        // 自动检查失败时保持静默，避免启动即弹窗打扰。
    }

    /// 手动检查：返回明确结果，由调用方决定 Toast / Alert。
    func checkManually() async -> UpdateCheckOutcome {
        let outcome = await performCheck()
        switch outcome {
        case .update(let release):
            availableRelease = release
        case .upToDate:
            availableRelease = nil
        case .failure(let message):
            lastErrorMessage = message
        }
        return outcome
    }

    private func performCheck() async -> UpdateCheckOutcome {
        isChecking = true
        defer {
            isChecking = false
            defaults.set(Date(), forKey: lastCheckKey)
        }

        var request = URLRequest(url: Self.releasesAPI)
        request.httpMethod = "GET"
        request.timeoutInterval = 20
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")
        request.setValue("PromptGenerator/\(currentVersion)", forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                return .failure("更新服务响应无效。")
            }
            guard http.statusCode == 200 else {
                if http.statusCode == 404 {
                    return .failure("仓库尚未发布 Release，当前已是最新开发版本。")
                }
                if http.statusCode == 403 {
                    return .failure("GitHub API 请求受限（可能触发频率限制），请稍后再试。")
                }
                return .failure("检查更新失败（HTTP \(http.statusCode)）。")
            }

            let decoder = JSONDecoder()
            let release = try decoder.decode(UpdateRelease.self, from: data)
            if Self.isNewer(release.version, than: currentVersion) {
                return .update(release)
            }
            return .upToDate(current: currentVersion)
        } catch {
            return .failure("检查更新失败：\(error.localizedDescription)")
        }
    }

    // MARK: - SemVer 比较

    static func isNewer(_ candidate: String, than current: String) -> Bool {
        let lhs = parse(candidate)
        let rhs = parse(current)

        let maxCount = max(lhs.core.count, rhs.core.count)
        for index in 0..<maxCount {
            let left = index < lhs.core.count ? lhs.core[index] : 0
            let right = index < rhs.core.count ? rhs.core[index] : 0
            if left != right { return left > right }
        }

        // 核心版本相同时：正式版 > 预发布版。
        if lhs.preRelease == nil && rhs.preRelease == nil { return false }
        if lhs.preRelease != nil && rhs.preRelease == nil { return false }
        if lhs.preRelease == nil && rhs.preRelease != nil { return true }
        return (lhs.preRelease ?? "") > (rhs.preRelease ?? "")
    }

    private static func parse(_ version: String) -> (core: [Int], preRelease: String?) {
        var value = version.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("v") || value.hasPrefix("V") { value = String(value.dropFirst()) }
        let parts = value.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)
        let coreString = parts.first.map(String.init) ?? value
        let core = coreString.split(separator: ".").map { component -> Int in
            let digits = component.prefix(while: { $0.isNumber })
            return Int(digits) ?? 0
        }
        let preRelease = parts.count > 1 ? String(parts[1]) : nil
        return (core, preRelease)
    }
}
