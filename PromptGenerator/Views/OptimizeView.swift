//
//  OptimizeView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI

struct OptimizeView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var toast: ToastCenter
    @Environment(\.horizontalSizeClass) private var sizeClass

    @StateObject private var viewModel = OptimizeViewModel()
    @FocusState private var inputFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                introCard
                inputCard
                directionCard
                actionArea
                if viewModel.usedOfflineMode {
                    NoticeBanner(
                        message: "未配置 API Key，本次使用离线规则优化。配置后可获得语义级重写与更精细的防畸形策略。",
                        systemImage: "wand.and.stars"
                    )
                }
                if viewModel.hasResult {
                    comparisonSection
                        .transition(.opacity)
                    if !viewModel.notes.isEmpty {
                        notesCard
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: 1000)
            .frame(maxWidth: .infinity)
        }
        .background(AppBackground())
        .navigationTitle("提示语优化")
        .compactNavigationTitle()
        .alert("优化失败", isPresented: errorBinding) {
            Button("好", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.hasResult)
    }

    // MARK: - 介绍

    private var introCard: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(Brand.warmGradient)
                    .frame(width: 54, height: 54)
                Image(systemName: "wand.and.stars")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("保留原意，全面增强")
                    .font(.title3.weight(.bold))
                Text("补充画质、细节、构图与光影，并自动生成负面提示词，降低人物畸形与画面崩坏概率。")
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
                title: "原始提示语",
                subtitle: "支持中文、英文或中英混合",
                systemImage: "text.alignleft"
            )

            ZStack(alignment: .topLeading) {
                if viewModel.input.isEmpty {
                    Text("粘贴需要优化的提示语，例如：一个女孩站在樱花树下，阳光很好")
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
                    .frame(minHeight: 150, maxHeight: 260)
                    .focused($inputFocused)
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
                        viewModel.input = ""
                        viewModel.optimized = ""
                        viewModel.negative = ""
                        viewModel.notes = ""
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .glassCard()
    }

    // MARK: - 优化方向

    private var directionCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(
                title: "优化方向",
                subtitle: "可多选，默认覆盖画质、细节、构图与光影",
                systemImage: "slider.horizontal.3"
            )

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 108), spacing: 8)],
                alignment: .leading,
                spacing: 8
            ) {
                ForEach(OptimizeDirection.allCases) { direction in
                    ChipView(
                        title: direction.title,
                        systemImage: direction.systemImage,
                        isSelected: viewModel.directions.contains(direction)
                    ) {
                        withAnimation(.easeInOut(duration: 0.16)) {
                            viewModel.toggle(direction)
                        }
                    }
                }
            }

            Divider()

            Toggle(isOn: $viewModel.addNegative) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("自动补充负面提示词")
                        .font(.subheadline.weight(.medium))
                    Text("过滤低质量、手部畸形、五官扭曲等问题")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .tint(Brand.accent)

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
        if viewModel.isWorking {
            HStack(spacing: 12) {
                ProgressView()
                    .controlSize(.small)
                Text("正在优化提示语…")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("取消", role: .destructive) {
                    viewModel.cancel()
                }
                .font(.subheadline.weight(.medium))
            }
            .glassCard(padding: 16)
        } else {
            PrimaryButton(
                title: "开始优化",
                systemImage: "wand.and.stars",
                isDisabled: !viewModel.canOptimize
            ) {
                inputFocused = false
                if !settings.hasAPIKey {
                    toast.show("未配置 API Key，使用离线规则优化", systemImage: "key.slash")
                }
                viewModel.optimize(settings: settings, history: history)
            }
        }
    }

    // MARK: - 对比

    @ViewBuilder
    private var comparisonSection: some View {
        if sizeClass == .regular {
            HStack(alignment: .top, spacing: 16) {
                originalCard
                resultCard
            }
        } else {
            VStack(spacing: 16) {
                originalCard
                resultCard
            }
        }
    }

    private var originalCard: some View {
        PromptResultCard(
            title: "原提示语",
            content: viewModel.input
        )
    }

    private var resultCard: some View {
        PromptResultCard(
            title: "优化结果",
            content: viewModel.optimized,
            negative: viewModel.negative,
            footerNote: viewModel.lastSavedID == nil ? nil : "已自动保存到历史记录"
        )
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("优化说明", systemImage: "checklist")
                .font(.subheadline.weight(.semibold))
            Text(viewModel.notes)
                .font(.caption)
                .foregroundStyle(.secondary)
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
