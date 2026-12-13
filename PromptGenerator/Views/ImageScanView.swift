//
//  ImageScanView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI
import PhotosUI

#if os(iOS)
import UIKit
#endif

struct ImageScanView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var toast: ToastCenter

    @StateObject private var viewModel = ImageScanViewModel()
    @State private var photoItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var showCameraUnavailable = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                introCard
                pickerCard
                if viewModel.hasImage {
                    actionArea
                }
                if let analysis = viewModel.analysis {
                    analysisCard(analysis)
                }
                if !viewModel.descriptionText.isEmpty {
                    PromptResultCard(title: "画面描述", content: viewModel.descriptionText)
                }
                if !viewModel.promptText.isEmpty {
                    PromptResultCard(
                        title: "生成提示语",
                        content: viewModel.promptText,
                        negative: viewModel.negativeText,
                        footerNote: viewModel.lastSavedID == nil ? nil : "已自动保存到历史记录"
                    )
                }
                if let notice = viewModel.noticeMessage {
                    NoticeBanner(message: notice, systemImage: "exclamationmark.triangle")
                }
            }
            .padding(16)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .background(AppBackground())
        .navigationTitle("图片生成提示语")
        .compactNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    photoItem = nil
                    viewModel.reset()
                } label: {
                    Label("重置", systemImage: "arrow.counterclockwise")
                }
                .disabled(!viewModel.hasImage)
            }
        }
        .onChange(of: photoItem) { newItem in
            guard let newItem else { return }
            Task {
                do {
                    guard let data = try await newItem.loadTransferable(type: Data.self),
                          let image = PlatformImage(data: data)
                    else {
                        await MainActor.run { toast.show("无法读取所选图片", systemImage: "exclamationmark.triangle") }
                        return
                    }
                    await MainActor.run { viewModel.setImage(image) }
                } catch {
                    await MainActor.run {
                        toast.show("读取图片失败：\(error.localizedDescription)", systemImage: "exclamationmark.triangle")
                    }
                }
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraPicker(image: Binding(
                get: { viewModel.image },
                set: { if let value = $0 { viewModel.setImage(value) } }
            ))
            .ignoresSafeArea()
        }
        .alert("无法使用相机", isPresented: $showCameraUnavailable) {
            Button("好", role: .cancel) {}
        } message: {
            Text("当前设备没有可用相机，或未授予相机权限。请在系统设置中允许「提示语生成器」访问相机。")
        }
        .alert("分析失败", isPresented: errorBinding) {
            Button("好", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - 介绍

    private var introCard: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(Brand.gradient)
                    .frame(width: 54, height: 54)
                Image(systemName: "photo.badge.magnifyingglass")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("看图写提示语")
                    .font(.title3.weight(.bold))
                Text("先用系统 Vision 识别画面与文字，再由多模态 AI 生成可复现这张图的提示语。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .glassCard()
    }

    // MARK: - 选择图片

    private var pickerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(
                title: "选择图片",
                subtitle: "支持相册照片与相机拍摄",
                systemImage: "photo.on.rectangle.angled"
            )

            if let image = viewModel.image {
                Image(platformImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 320)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                    )
                    .transition(.opacity)
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "photo")
                        .font(.system(size: 38, weight: .light))
                        .foregroundStyle(.secondary)
                    Text("还没有选择图片")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 180)
                .background(
                    Color.appSecondaryBackground.opacity(0.5),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                )
            }

            HStack(spacing: 10) {
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label("从相册选择", systemImage: "photo.on.rectangle")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(Brand.accent)

                #if os(iOS)
                Button {
                    if UIImagePickerController.isSourceTypeAvailable(.camera) {
                        showCamera = true
                    } else {
                        showCameraUnavailable = true
                    }
                } label: {
                    Label("拍照", systemImage: "camera")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(Brand.accent)
                #endif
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

    // MARK: - 分析

    @ViewBuilder
    private var actionArea: some View {
        if viewModel.isAnalyzing {
            HStack(spacing: 12) {
                ProgressView()
                    .controlSize(.small)
                Text("正在识别图片并生成提示语…")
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
                title: viewModel.promptText.isEmpty ? "识别并生成提示语" : "重新生成",
                systemImage: "sparkles",
                isDisabled: !viewModel.hasImage
            ) {
                if !settings.hasAPIKey {
                    toast.show("未配置 API Key，将使用本地 Vision 识别", systemImage: "key.slash")
                }
                viewModel.analyze(settings: settings, history: history)
            }
        }
    }

    private func analysisCard(_ analysis: VisionAnalyzer.Analysis) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Vision 识别结果", systemImage: "viewfinder")
                .font(.subheadline.weight(.semibold))
            if !analysis.labels.isEmpty {
                Text("标签：\(analysis.labels.prefix(8).joined(separator: "、"))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !analysis.recognizedText.isEmpty {
                Text("文字：\(analysis.recognizedText.prefix(6).joined(separator: "；"))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: 14)
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}

// MARK: - 相机（仅 iOS）

#if os(iOS)
struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        picker.allowsEditing = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        private let parent: CameraPicker

        init(_ parent: CameraPicker) {
            self.parent = parent
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let picked = info[.originalImage] as? UIImage {
                parent.image = picked
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
#else
struct CameraPicker: View {
    @Binding var image: PlatformImage?

    var body: some View {
        EmptyView()
    }
}
#endif
