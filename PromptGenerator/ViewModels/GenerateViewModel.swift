//
//  GenerateViewModel.swift
//  提示语生成器 (Prompt Generator)
//

import Foundation
import SwiftUI

@MainActor
final class GenerateViewModel: ObservableObject {
    @Published var input: String = ""
    @Published var output: String = ""
    @Published var mode: GenerateMode = .image
    @Published var style: PromptStyle = .none
    @Published var isStreaming = false
    @Published var errorMessage: String?
    @Published var lastSavedID: UUID?
    @Published var usedOfflineMode = false

    private var task: Task<Void, Never>?
    private let service = DoubaoService.shared

    var canGenerate: Bool {
        !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isStreaming
    }

    func generate(settings: SettingsStore, history: HistoryStore) {
        let snapshot = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !snapshot.isEmpty else { return }

        task?.cancel()
        output = ""
        errorMessage = nil
        lastSavedID = nil
        isStreaming = true

        guard settings.hasAPIKey else {
            output = PromptEngine.localGeneration(input: snapshot, mode: mode, style: style)
            usedOfflineMode = true
            isStreaming = false
            save(snapshot: snapshot, history: history)
            return
        }

        usedOfflineMode = false
        let system = PromptEngine.generationSystem(mode: mode, style: style)
        let turns = [
            ChatTurn(role: "system", text: system),
            ChatTurn(role: "user", text: snapshot)
        ]

        task = Task { [weak self] in
            guard let self else { return }
            do {
                for try await delta in self.service.streamChat(
                    apiKey: settings.apiKey,
                    baseURL: settings.resolvedBaseURL,
                    model: settings.resolvedModelID,
                    turns: turns,
                    temperature: 0.7
                ) {
                    if Task.isCancelled { return }
                    self.output += delta
                }
                if Task.isCancelled { return }
                let cleaned = PromptEngine.cleanedOutput(self.output)
                guard !cleaned.isEmpty else { throw DoubaoError.emptyResponse }
                self.output = cleaned
                self.save(snapshot: snapshot, history: history)
            } catch {
                if !Task.isCancelled {
                    self.errorMessage = error.localizedDescription
                }
            }
            self.isStreaming = false
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
        isStreaming = false
    }

    func save(snapshot: String, history: HistoryStore) {
        let content = output.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !content.isEmpty else { return }
        if let id = lastSavedID, let existing = history.record(with: id) {
            var updated = existing
            updated.content = content
            history.update(updated)
            return
        }
        let record = PromptRecord(
            title: PromptEngine.recordTitle(from: snapshot, category: .generation),
            content: content,
            category: .generation
        )
        history.add(record)
        lastSavedID = record.id
        Platform.successFeedback()
    }

    func reset() {
        task?.cancel()
        task = nil
        input = ""
        output = ""
        errorMessage = nil
        lastSavedID = nil
        isStreaming = false
    }

}
