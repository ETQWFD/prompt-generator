//
//  ReasoningViewModel.swift
//  提示语生成器 (Prompt Generator)
//

import Foundation
import SwiftUI

struct ReasoningSection: Identifiable {
    let id = UUID()
    let title: String
    let content: String
}

@MainActor
final class ReasoningViewModel: ObservableObject {
    @Published var mode: ReasoningMode = .reverse
    @Published var input: String = ""
    @Published var rawOutput: String = ""
    @Published var sections: [ReasoningSection] = []
    @Published var isWorking = false
    @Published var errorMessage: String?
    @Published var lastSavedID: UUID?

    private let service = DoubaoService.shared
    private var task: Task<Void, Never>?

    var canRun: Bool {
        !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isWorking
    }

    func run(settings: SettingsStore, history: HistoryStore) {
        let snapshot = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !snapshot.isEmpty else { return }
        guard settings.hasAPIKey else {
            errorMessage = DoubaoError.missingAPIKey.localizedDescription
            return
        }

        task?.cancel()
        rawOutput = ""
        sections = []
        errorMessage = nil
        lastSavedID = nil
        isWorking = true

        let system = PromptEngine.reasoningSystem(mode: mode)
        let turns = [
            ChatTurn(role: "system", text: system),
            ChatTurn(role: "user", text: snapshot)
        ]

        task = Task { [weak self] in
            guard let self else { return }
            do {
                let raw = try await self.service.complete(
                    apiKey: settings.apiKey,
                    baseURL: settings.resolvedBaseURL,
                    model: settings.resolvedModelID,
                    turns: turns,
                    temperature: 0.5
                )
                self.rawOutput = raw
                let markers = self.mode == .reverse
                    ? ["【反推提示语】", "【关键要素】", "【负面提示词】"]
                    : ["【预期画面】", "【可能偏差】", "【改进建议】"]
                let parsed = PromptEngine.sections(raw, markers: markers)
                self.sections = parsed.map { ReasoningSection(title: $0.title, content: $0.content) }
                if self.sections.isEmpty {
                    self.sections = [ReasoningSection(title: "分析结果", content: raw)]
                }
                self.save(snapshot: snapshot, history: history)
            } catch {
                if !Task.isCancelled {
                    self.errorMessage = error.localizedDescription
                }
            }
            self.isWorking = false
        }
    }

    func save(snapshot: String, history: HistoryStore) {
        guard !rawOutput.isEmpty else { return }
        let primary = sections.first?.content ?? rawOutput
        let negative = sections.first { $0.title.contains("负面") }?.content
        let category: PromptCategory = mode == .reverse ? .reverse : .forward

        if let id = lastSavedID, let existing = history.record(with: id) {
            var updated = existing
            updated.content = primary
            updated.negativePrompt = negative
            history.update(updated)
            return
        }

        let record = PromptRecord(
            title: PromptEngine.recordTitle(from: snapshot, category: category),
            content: primary,
            negativePrompt: negative,
            sourceText: snapshot,
            category: category,
            note: rawOutput
        )
        history.add(record)
        lastSavedID = record.id
    }

    func resetResult() {
        rawOutput = ""
        sections = []
        errorMessage = nil
        lastSavedID = nil
    }

    func cancel() {
        task?.cancel()
        task = nil
        isWorking = false
    }

}
