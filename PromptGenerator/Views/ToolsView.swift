//
//  ToolsView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI

struct ToolsView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                headerCard
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 160), spacing: 12)],
                    spacing: 12
                ) {
                    NavigationLink {
                        TranslateView()
                    } label: {
                        ToolCard(
                            title: "中英互译",
                            subtitle: "保留术语与格式",
                            systemImage: "character.book.closed.fill",
                            gradient: Brand.gradient
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        ReasoningView()
                    } label: {
                        ToolCard(
                            title: "正反推理",
                            subtitle: "从结果反推 / 从提示语预判",
                            systemImage: "arrow.triangle.2.circlepath",
                            gradient: Brand.warmGradient
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        TemplatesView()
                    } label: {
                        ToolCard(
                            title: "提示词百宝箱",
                            subtitle: "\(PromptLibrary.categories.count) 个分类 · \(PromptLibrary.totalTemplateCount) 个模板",
                            systemImage: "square.grid.2x2.fill",
                            gradient: LinearGradient(
                                colors: [Color(red: 0.20, green: 0.68, blue: 0.62), Color(red: 0.16, green: 0.52, blue: 0.72)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        TemplatesView(startWithTechniques: true)
                    } label: {
                        ToolCard(
                            title: "生图技巧",
                            subtitle: "\(PromptLibrary.imageTechniques.count) 条实战经验",
                            systemImage: "lightbulb.fill",
                            gradient: LinearGradient(
                                colors: [Color(red: 0.95, green: 0.66, blue: 0.25), Color(red: 0.90, green: 0.42, blue: 0.30)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        HistoryView()
                    } label: {
                        ToolCard(
                            title: "历史记录",
                            subtitle: "搜索、收藏与管理",
                            systemImage: "clock.fill",
                            gradient: LinearGradient(
                                colors: [Color(red: 0.36, green: 0.42, blue: 0.92), Color(red: 0.52, green: 0.40, blue: 0.95)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .background(AppBackground())
        .navigationTitle("工具箱")
        .compactNavigationTitle()
    }

    private var headerCard: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(Brand.gradient)
                    .frame(width: 54, height: 54)
                Image(systemName: "wrench.and.screwdriver.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("提示语工具箱")
                    .font(.title3.weight(.bold))
                Text("翻译、推演、模板与技巧，围绕提示词创作的一站式原生工具。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .glassCard()
    }
}

private struct ToolCard: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let gradient: LinearGradient

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(gradient)
                    .frame(width: 46, height: 46)
                Image(systemName: systemImage)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack {
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
