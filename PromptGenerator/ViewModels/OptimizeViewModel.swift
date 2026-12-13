//
//  OptimizeViewModel.swift
//  提示语生成器 (Prompt Generator)
//

import Foundation
import SwiftUI

@MainActor
final class OptimizeViewModel: ObservableObject {
    @Published var input: String = ""
    @Published var optimized: String = ""
    @Published var negative: String = ""
    @Published var notes: String = ""
    @Published var style: PromptStyle = .none
    @Published var directions: Set<OptimizeDirection> = [.quality, .detail, .composition, .lighting]
    @Published var addNegative: Bool = true
    @Published var isWorking = false
    @Published var errorMessage: String?
    @Published var lastSavedID: UUID?
    @Published var usedOfflineMode = false

    private let service = DoubaoService.shared
    private var task: Task<Void, Never>?

    var canOptimize: Bool {
        !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isWorking
    }

    var hasResult: Bool {
        !optimized.isEmpty
    }

    func optimize(settings: SettingsStore, history: HistoryStore) {
        let snapshot = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !snapshot.isEmpty else { return }

        task?.cancel()
        optimized = ""
        negative = ""
        notes = ""
        errorMessage = nil
        lastSavedID = nil
        isWorking = true

        guard settings.hasAPIKey else {
            let local = PromptEngine.localOptimize(prompt: snapshot, directions: Array(directions), style: style)
            optimized = local.optimized
            negative = local.negative
            notes = local.notes
            usedOfflineMode = true
            isWorking = false
            save(snapshot: snapshot, history: history)
            return
        }

        usedOfflineMode = false
        let directionArray = Array(directions).sorted { $0.rawValue < $1.rawValue }
        let system = PromptEngine.optimizationSystem(directions: directionArray, addNegative: addNegative)
        let turns = [
            ChatTurn(role: "system", text: system),
            ChatTurn(role: "user", text: "请优化以下提示语：\n\n\(snapshot)")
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
                let parsed = PromptEngine.parseOptimization(raw, style: self.style)
                self.optimized = parsed.optimized
                self.negative = self.addNegative ? parsed.negative : ""
                self.notes = parsed.notes
                self.save(snapshot: snapshot, history: history)
            } catch {
                if !Task.isCancelled {
                    self.errorMessage = error.localizedDescription
                }
            }
            self.isWorking = false
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
        isWorking = false
    }

    func save(snapshot: String, history: HistoryStore) {
        guard !optimized.isEmpty else { return }
        if let id = lastSavedID, let existing = history.record(with: id) {
            var updated = existing
            updated.content = optimized
            updated.negativePrompt = negative.isEmpty ? nil : negative
            history.update(updated)
            return
        }
        let record = PromptRecord(
            title: PromptEngine.recordTitle(from: snapshot, category: .optimization),
            content: optimized,
            negativePrompt: negative.isEmpty ? nil : negative,
            sourceText: snapshot,
            category: .optimization
        )
        history.add(record)
        lastSavedID = record.id
        Platform.successFeedback()
    }

    func toggle(_ direction: OptimizeDirection) {
        if directions.contains(direction) {
            directions.remove(direction)
        } else {
            directions.insert(direction)
        }
    }

}
