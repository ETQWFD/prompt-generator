//
//  GenerateView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI

struct GenerateView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var toast: ToastCenter

    @StateObject private var viewModel = GenerateViewModel()
    @State private var showTemplates = false
    @FocusState private var inputFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                heroCard
                inputCard
                optionsCard
                actionArea
                if viewModel.usedOfflineMode {
                    NoticeBanner(
                        message: "尚未配置 API Key，本次使用内置离线模板生成。前往「我的 → 设置」填写火山方舟 API Key 后，可获得更专业的 AI 结果。",
                        systemImage: "key.slash"
                    )
                }
                if viewModel.isStreaming || !viewModel.output.isEmpty {
                    PromptResultCard(
                        title: "生成结果",
                        content: viewModel.output,
                        isStreaming: viewModel.isStreaming,
                        footerNote: viewModel.lastSavedID == nil ? nil : "已自动保存到历史记录"
                    )
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                tipsCard
            }
            .padding(16)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
        }
        .background(AppBackground())
        .navigationTitle("提示语生成器")
        .compactNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showTemplates = true
                } label: {
                    Label("模板库", systemImage: "square.grid.2x2")
                }
            }
        }
        .sheet(isPresented: $showTemplates) {
            TemplatesView(isModal: true) { template in
                viewModel.input = template.prompt
                inputFocused = false
            }
            .environmentObject(toast)
        }
        .alert("生成失败", isPresented: errorBinding) {
            Button("好", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.output)
    }

    // MARK: - 顶部介绍

    private var heroCard: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(Brand.gradient)
                    .frame(width: 54, height: 54)
                Image(systemName: "sparkles")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("把想法变成专业提示语")
                    .font(.title3.weight(.bold))
                Text("描述你的需求，AI 会补齐构图、光影、材质与画质细节，并默认规避人物畸形。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .glassCard()
    }

    // MARK: - 输入

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "需求描述",
                subtitle: "越具体越好：主体、场景、风格、用途",
                systemImage: "square.and.pencil"
            )

            ZStack(alignment: .topLeading) {
                if viewModel.input.isEmpty {
                    Text(viewModel.mode.hint)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 14)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $viewModel.input)
                    .font(.body)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .frame(minHeight: 150, maxHeight: 240)
                    .focused($inputFocused)
                    .background(Color.clear)
            }
            .background(
                Color.appSecondaryBackground.opacity(0.55),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
            )

            HStack {
                Text("\(viewModel.input.count) 字")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Spacer()
                if !viewModel.input.isEmpty {
                    Button("清空") {
                        withAnimation { viewModel.input = "" }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .glassCard()
    }

    // MARK: - 选项

    private var optionsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "生成类型", systemImage: "slider.horizontal.3")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(GenerateMode.allCases) { mode in
                        ChipView(
                            title: mode.title,
                            systemImage: mode.systemImage,
                            isSelected: viewModel.mode == mode
                        ) {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                viewModel.mode = mode
                            }
                        }
                    }
                }
                .padding(.vertical, 2)
            }

            Divider()

            HStack {
                Text("视觉风格")
                    .font(.subheadline.weight(.medium))
                Spacer()
                Text(viewModel.style.title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(PromptStyle.allCases) { style in
                        ChipView(
                            title: style.title,
                            isSelected: viewModel.style == style
                        ) {
                            viewModel.style = style
                        }
                    }
                }
                .padding(.vertical, 2)
            }

            HStack(spacing: 6) {
                Image(systemName: "cpu")
                    .font(.caption)
                Text("当前模型：\(settings.resolvedModelID)")
                    .font(.caption)
                    .lineLimit(1)
                Spacer()
            }
            .foregroundStyle(.secondary)
        }
        .glassCard()
    }

    // MARK: - 操作

    @ViewBuilder
    private var actionArea: some View {
        if viewModel.isStreaming {
            HStack(spacing: 12) {
                ProgressView()
                    .controlSize(.small)
                Text("正在生成，请稍候…")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("停止", role: .destructive) {
                    viewModel.cancel()
                }
                .font(.subheadline.weight(.medium))
            }
            .glassCard(padding: 16)
        } else {
            PrimaryButton(
                title: "生成提示语",
                systemImage: "sparkles",
                isDisabled: !viewModel.canGenerate
            ) {
                inputFocused = false
                if !settings.hasAPIKey {
                    toast.show("未配置 API Key，使用离线模板生成", systemImage: "key.slash")
                }
                viewModel.generate(settings: settings, history: history)
            }
        }
    }

    // MARK: - 小技巧

    private var tipsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("提示词小技巧", systemImage: "lightbulb.fill")
                .font(.subheadline.weight(.semibold))
            Text("· 用「主体 + 动作 + 环境 + 构图 + 光线 + 风格」的结构描述\n· 人物场景请注明自然五官、完整手指，降低畸形概率\n· 生成后可在「优化」页一键增强画质与细节")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: 16)
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}
