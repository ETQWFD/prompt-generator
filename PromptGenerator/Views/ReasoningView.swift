//
//  ReasoningView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI

struct ReasoningView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var toast: ToastCenter

    @StateObject private var viewModel = ReasoningViewModel()
    @FocusState private var inputFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                introCard
                modeCard
                inputCard
                actionArea
                ForEach(viewModel.sections) { section in
                    PromptResultCard(title: section.title, content: section.content)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
            .padding(16)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .background(AppBackground())
        .navigationTitle("正反推理")
        .compactNavigationTitle()
        .alert("分析失败", isPresented: errorBinding) {
            Button("好", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onChange(of: viewModel.mode) { _ in
            viewModel.resetResult()
        }
    }

    private var introCard: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(Brand.gradient)
                    .frame(width: 54, height: 54)
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("双向推演提示词")
                    .font(.title3.weight(.bold))
                Text("从结果反推提示语，或从提示语预判结果，快速验证方向是否正确。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .glassCard()
    }

    private var modeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("推理模式", selection: $viewModel.mode) {
                ForEach(ReasoningMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            Text(viewModel.mode.summary)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .glassCard(padding: 16)
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: viewModel.mode == .reverse ? "目标结果描述" : "待预判的提示语",
                subtitle: viewModel.mode == .reverse ? "描述你希望最终看到的画面或效果" : "输入现有提示语，AI 将推导可能得到的结果",
                systemImage: viewModel.mode.systemImage
            )

            ZStack(alignment: .topLeading) {
                if viewModel.input.isEmpty {
                    Text(viewModel.mode.placeholder)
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
                        viewModel.resetResult()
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
                Text("正在分析…")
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
                title: viewModel.mode == .reverse ? "反推提示语" : "预判效果",
                systemImage: viewModel.mode.systemImage,
                isDisabled: !viewModel.canRun
            ) {
                inputFocused = false
                if !settings.hasAPIKey {
                    toast.show("该功能需要配置 API Key", systemImage: "key.slash")
                }
                viewModel.run(settings: settings, history: history)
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
