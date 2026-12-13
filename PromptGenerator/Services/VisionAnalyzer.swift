//
//  VisionAnalyzer.swift
//  提示语生成器 (Prompt Generator)
//
//  使用系统 Vision 框架做离线图像理解：场景分类 + 文字识别。
//  识别结果会作为多模态 AI 的补充上下文，AI 不可用时也能生成基础提示语。
//

import Foundation
import Vision
import CoreGraphics

enum VisionError: LocalizedError, Sendable {
    case unsupportedImage
    case requestFailed(String)

    var errorDescription: String? {
        switch self {
        case .unsupportedImage:
            return "无法读取这张图片，请更换一张后重试。"
        case .requestFailed(let message):
            return "图像识别失败：\(message)"
        }
    }
}

enum VisionAnalyzer {
    struct Analysis: Sendable {
        let labels: [String]
        let recognizedText: [String]

        var labelSummary: String {
            labels.prefix(8).joined(separator: "、")
        }

        var textSummary: String {
            recognizedText.prefix(6).joined(separator: "；")
        }

        var contextForAI: String {
            var parts: [String] = []
            if !labels.isEmpty {
                parts.append("视觉分类标签：\(labels.prefix(10).joined(separator: ", "))")
            }
            if !recognizedText.isEmpty {
                parts.append("图片中的文字：\(recognizedText.prefix(8).joined(separator: " | "))")
            }
            if parts.isEmpty { parts.append("未识别出明确标签") }
            return parts.joined(separator: "\n")
        }
    }

    static func analyze(_ image: PlatformImage) async throws -> Analysis {
        guard let cgImage = image.cgImageValue else { throw VisionError.unsupportedImage }

        return try await Task.detached(priority: .userInitiated) {
            let classifyRequest = VNClassifyImageRequest()
            let textRequest = VNRecognizeTextRequest()
            textRequest.recognitionLevel = .accurate
            textRequest.usesLanguageCorrection = true
            textRequest.recognitionLanguages = ["zh-Hans", "en-US"]

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([classifyRequest, textRequest])
            } catch {
                throw VisionError.requestFailed(error.localizedDescription)
            }

            let labels = (classifyRequest.results ?? [])
                .filter { $0.confidence > 0.12 }
                .prefix(12)
                .map { $0.identifier.replacingOccurrences(of: "_", with: " ") }

            let texts = (textRequest.results ?? [])
                .compactMap { observation -> String? in
                    guard let candidate = observation.topCandidates(1).first else { return nil }
                    let value = candidate.string.trimmingCharacters(in: .whitespacesAndNewlines)
                    return value.isEmpty ? nil : value
                }

            return Analysis(labels: Array(labels), recognizedText: Array(texts.prefix(12)))
        }.value
    }
}
