//
//  ImageScanViewModel.swift
//  提示语生成器 (Prompt Generator)
//

import Foundation
import SwiftUI

@MainActor
final class ImageScanViewModel: ObservableObject {
    @Published var image: PlatformImage?
    @Published var analysis: VisionAnalyzer.Analysis?
    @Published var descriptionText: String = ""
    @Published var promptText: String = ""
    @Published var negativeText: String = ""
    @Published var isAnalyzing = false
    @Published var errorMessage: String?
    @Published var noticeMessage: String?
    @Published var lastSavedID: UUID?
    @Published var usedOfflineMode = false

    private let service = DoubaoService.shared
    private var task: Task<Void, Never>?

    var hasImage: Bool { image != nil }

    func setImage(_ newImage: PlatformImage) {
        task?.cancel()
        image = newImage
        analysis = nil
        descriptionText = ""
        promptText = ""
        negativeText = ""
        errorMessage = nil
        noticeMessage = nil
        lastSavedID = nil
        isAnalyzing = false
    }

    func analyze(settings: SettingsStore, history: HistoryStore) {
        guard let image else { return }

        task?.cancel()
        descriptionText = ""
        promptText = ""
        negativeText = ""
        analysis = nil
        errorMessage = nil
        noticeMessage = nil
        lastSavedID = nil
        isAnalyzing = true

        let base64 = image.jpegBase64(maxDimension: 1280, quality: 0.72)

        task = Task { [weak self] in
            guard let self else { return }

            var visionResult: VisionAnalyzer.Analysis?
            do {
                visionResult = try await VisionAnalyzer.analyze(image)
                self.analysis = visionResult
            } catch {
                self.noticeMessage = "系统视觉识别未完成：\(error.localizedDescription)"
            }

            guard settings.hasAPIKey else {
                self.applyLocalResult(visionResult)
                self.usedOfflineMode = true
                self.save(visionResult: visionResult, history: history)
                self.isAnalyzing = false
                return
            }

            let context = visionResult?.contextForAI ?? "未获得系统视觉标签"
            let userText = """
            请分析这张图片，并生成能够复现它的提示语。
            以下是系统视觉框架给出的参考信息（可能不完整，请以图片为准）：
            \(context)
            """
            let turns = [
                ChatTurn(role: "system", text: PromptEngine.imageSystem()),
                ChatTurn(role: "user", text: userText, imageBase64: base64)
            ]

            do {
                let raw = try await self.service.complete(
                    apiKey: settings.apiKey,
                    baseURL: settings.resolvedBaseURL,
                    model: settings.resolvedModelID,
                    turns: turns,
                    temperature: 0.5
                )
                let parsed = PromptEngine.parseImageResult(raw)
                self.descriptionText = parsed.description
                self.promptText = parsed.prompt
                self.negativeText = parsed.negative
                if self.descriptionText.isEmpty {
                    self.descriptionText = visionResult?.labelSummary ?? "已完成图像分析"
                }
                self.usedOfflineMode = false
                self.save(visionResult: visionResult, history: history)
            } catch {
                self.noticeMessage = "多模态分析失败，已回退到本地视觉识别：\(error.localizedDescription)"
                self.applyLocalResult(visionResult)
                self.usedOfflineMode = true
                self.save(visionResult: visionResult, history: history)
            }
            self.isAnalyzing = false
        }
    }

    private func applyLocalResult(_ analysis: VisionAnalyzer.Analysis?) {
        let local = PromptEngine.localImagePrompt(
            labels: analysis?.labels ?? [],
            recognizedText: analysis?.recognizedText ?? []
        )
        descriptionText = local.description
        promptText = local.prompt
        negativeText = local.negative
    }

    private func save(visionResult: VisionAnalyzer.Analysis?, history: HistoryStore) {
        guard !promptText.isEmpty else { return }
        let titleBase = visionResult?.labels.first ?? "识图"
        let record = PromptRecord(
            title: "图片 · \(titleBase)",
            content: promptText,
            negativePrompt: negativeText.isEmpty ? nil : negativeText,
            sourceText: descriptionText,
            category: .image
        )
        history.add(record)
        lastSavedID = record.id
        Platform.successFeedback()
    }

    func reset() {
        task?.cancel()
        task = nil
        image = nil
        analysis = nil
        descriptionText = ""
        promptText = ""
        negativeText = ""
        errorMessage = nil
        noticeMessage = nil
        isAnalyzing = false
        lastSavedID = nil
    }

    func cancel() {
        task?.cancel()
        task = nil
        isAnalyzing = false
    }

}
