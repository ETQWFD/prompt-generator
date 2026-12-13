//
//  ProfileView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var toast: ToastCenter
    @EnvironmentObject private var updateChecker: UpdateChecker

    @State private var isChecking = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                profileHeader
                statsRow
                menuCard
                updateCard
                footer
            }
            .padding(16)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(AppBackground())
        .navigationTitle("我的")
        .compactNavigationTitle()
    }

    private var profileHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Brand.gradient)
                    .frame(width: 78, height: 78)
                    .shadow(color: Brand.accent.opacity(0.3), radius: 18, x: 0, y: 8)
                Image(systemName: "sparkles")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 5) {
                Text("提示语生成器")
                    .font(.title2.weight(.bold))
                Text("把模糊的想法，变成专业可用的提示语")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 8) {
                Text("v\(updateChecker.currentVersion)")
                Text("·")
                Text("iOS 16+ / macOS 13+")
                Text("·")
                Text("MIT")
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(.thinMaterial, in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatCard(
                value: "\(history.records.count)",
                title: "历史记录",
                systemImage: "clock.fill"
            )
            StatCard(
                value: "\(history.favoriteCount)",
                title: "收藏提示语",
                systemImage: "star.fill"
            )
        }
    }

    private var menuCard: some View {
        VStack(spacing: 0) {
            NavigationLink {
                HistoryView()
            } label: {
                ProfileRow(
                    title: "历史记录",
                    subtitle: "搜索、收藏与删除",
                    systemImage: "clock.arrow.circlepath",
                    detail: "\(history.records.count) 条"
                )
            }
            .buttonStyle(.plain)

            Divider().padding(.leading, 54)

            NavigationLink {
                TemplatesView()
            } label: {
                ProfileRow(
                    title: "提示词百宝箱",
                    subtitle: "\(PromptLibrary.categories.count) 个分类，\(PromptLibrary.totalTemplateCount) 个模板",
                    systemImage: "square.grid.2x2.fill",
                    detail: nil
                )
            }
            .buttonStyle(.plain)

            Divider().padding(.leading, 54)

            NavigationLink {
                SettingsView()
            } label: {
                ProfileRow(
                    title: "设置",
                    subtitle: "API Key、模型、外观与数据",
                    systemImage: "gearshape.fill",
                    detail: nil
                )
            }
            .buttonStyle(.plain)
        }
        .glassCard(padding: 0, cornerRadius: 20)
    }

    private var updateCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("版本更新", systemImage: "arrow.down.circle.fill")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("v\(updateChecker.currentVersion)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text("通过 GitHub Releases 检查最新版本，发现更新后可前往 App Store 或 GitHub 下载。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 10) {
                Button {
                    checkUpdates()
                } label: {
                    HStack(spacing: 6) {
                        if isChecking { ProgressView().controlSize(.small) }
                        Text(isChecking ? "检查中…" : "检查更新")
                    }
                    .font(.subheadline.weight(.medium))
                }
                .buttonStyle(.bordered)
                .tint(Brand.accent)
                .disabled(isChecking)

                Link(destination: UpdateChecker.repositoryPage) {
                    Label("GitHub", systemImage: "link")
                        .font(.subheadline.weight(.medium))
                }
                .buttonStyle(.bordered)
                .tint(Brand.accent)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }

    private var footer: some View {
        VStack(spacing: 6) {
            Text("Prompt Generator · 开源软件")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("Copyright © 2026 龙腾OS (ETQWFD). Licensed under the MIT License.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
            Text("所有数据仅保存在本机，不收集任何个人信息。")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 4)
        .padding(.bottom, 16)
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
                toast.show("检查更新失败", systemImage: "exclamationmark.triangle")
                updateChecker.lastErrorMessage = message
            }
        }
    }
}

private struct StatCard: View {
    let value: String
    let title: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Brand.accent)
            Text(value)
                .font(.title2.weight(.bold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }
}

private struct ProfileRow: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let detail: String?

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Brand.accent.opacity(0.12))
                    .frame(width: 34, height: 34)
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Brand.accent)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            if let detail {
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Image(systemName: "chevron.right")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }
}
