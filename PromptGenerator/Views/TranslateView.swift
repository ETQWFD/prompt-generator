//
//  TranslateView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI

struct TranslateView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var toast: ToastCenter

    @StateObject private var viewModel = TranslateViewModel()
    @FocusState private var inputFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                introCard
                directionCard
                inputCard
                actionArea
                if !viewModel.output.isEmpty {
                    PromptResultCard(
                        title: "翻译结果",
                        content: viewModel.output,
                        footerNote: viewModel.lastSavedID == nil ? nil : "已自动保存到历史记录"
                    )
                }
            }
            .padding(16)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .background(AppBackground())
        .navigationTitle("中英互译")
        .compactNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    withAnimation { viewModel.swap() }
                } label: {
                    Label("互换", systemImage: "arrow.left.arrow.right")
                }
                .disabled(viewModel.input.isEmpty && viewModel.output.isEmpty)
            }
        }
        .alert("翻译失败", isPresented: errorBinding) {
            Button("好", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var introCard: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(Brand.gradient)
                    .frame(width: 54, height: 54)
                Image(systemName: "character.book.closed.fill")
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("专业提示词翻译")
                    .font(.title3.weight(.bold))
                Text("保留专业术语、权重语法与换行格式，译文可直接用于生图模型。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .glassCard()
    }

    private var directionCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "翻译方向", systemImage: "arrow.left.arrow.right")
            Picker("翻译方向", selection: $viewModel.direction) {
                ForEach(TranslationDirection.allCases) { direction in
                    Text(direction.title).tag(direction)
                }
            }
            .pickerStyle(.segmented)
        }
        .glassCard(padding: 16)
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: viewModel.direction == .chineseToEnglish ? "中文提示语" : "英文提示语",
                subtitle: "支持长提示词与多行结构",
                systemImage: "text.quote"
            )

            ZStack(alignment: .topLeading) {
                if viewModel.input.isEmpty {
                    Text(viewModel.direction.placeholder)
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
                    .frame(minHeight: 160, maxHeight: 300)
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
                Text("\(viewModel.input.count) 字符")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Spacer()
                if !viewModel.input.isEmpty {
                    Button("清空") {
                        viewModel.input = ""
                        viewModel.output = ""
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .glassCard()
    }

    @ViewBuilder
    private var actionArea: some View {
        if viewModel.isWorking {
            HStack(spacing: 12) {
                ProgressView()
                    .controlSize(.small)
                Text("正在翻译…")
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
                title: "开始翻译",
                systemImage: "character.book.closed",
                isDisabled: !viewModel.canTranslate
            ) {
                inputFocused = false
                if !settings.hasAPIKey {
                    toast.show("翻译需要配置 API Key", systemImage: "key.slash")
                }
                viewModel.translate(settings: settings, history: history)
            }
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}
