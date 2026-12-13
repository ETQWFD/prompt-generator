//
//  TranslateViewModel.swift
//  提示语生成器 (Prompt Generator)
//

import Foundation
import SwiftUI

@MainActor
final class TranslateViewModel: ObservableObject {
    @Published var direction: TranslationDirection = .chineseToEnglish
    @Published var input: String = ""
    @Published var output: String = ""
    @Published var isWorking = false
    @Published var errorMessage: String?
    @Published var lastSavedID: UUID?

    private let service = DoubaoService.shared
    private var task: Task<Void, Never>?

    var canTranslate: Bool {
        !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isWorking
    }

    func translate(settings: SettingsStore, history: HistoryStore) {
        let snapshot = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !snapshot.isEmpty else { return }
        guard settings.hasAPIKey else {
            errorMessage = DoubaoError.missingAPIKey.localizedDescription
            return
        }

        task?.cancel()
        output = ""
        errorMessage = nil
        lastSavedID = nil
        isWorking = true

        let system = PromptEngine.translationSystem(direction: direction)
        let turns = [
            ChatTurn(role: "system", text: system),
            ChatTurn(role: "user", text: snapshot)
        ]

        task = Task { [weak self] in
            guard let self else { return }
            do {
                let result = try await self.service.complete(
                    apiKey: settings.apiKey,
                    baseURL: settings.resolvedBaseURL,
                    model: settings.resolvedModelID,
                    turns: turns,
                    temperature: 0.2
                )
                self.output = PromptEngine.cleanedOutput(result)
                self.save(snapshot: snapshot, history: history)
            } catch {
                if !Task.isCancelled {
                    self.errorMessage = error.localizedDescription
                }
            }
            self.isWorking = false
        }
    }

    func swap() {
        let oldInput = input
        input = output
        output = oldInput
        direction = direction == .chineseToEnglish ? .englishToChinese : .chineseToEnglish
        errorMessage = nil
    }

    func cancel() {
        task?.cancel()
        task = nil
        isWorking = false
    }

    func save(snapshot: String, history: HistoryStore) {
        guard !output.isEmpty else { return }
        if let id = lastSavedID, let existing = history.record(with: id) {
            var updated = existing
            updated.content = output
            history.update(updated)
            return
        }
        let record = PromptRecord(
            title: "翻译 · " + PromptEngine.recordTitle(from: snapshot, category: .translation),
            content: output,
            sourceText: snapshot,
            category: .translation
        )
        history.add(record)
        lastSavedID = record.id
    }

}
