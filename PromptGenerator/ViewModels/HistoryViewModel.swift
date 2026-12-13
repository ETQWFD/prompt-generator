//
//  HistoryViewModel.swift
//  提示语生成器 (Prompt Generator)
//

import Foundation
import SwiftUI

@MainActor
final class HistoryViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var favoritesOnly: Bool = false

    func filtered(_ records: [PromptRecord]) -> [PromptRecord] {
        let keyword = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return records.filter { record in
            if favoritesOnly && !record.isFavorite { return false }
            guard !keyword.isEmpty else { return true }
            return record.displayTitle.localizedCaseInsensitiveContains(keyword)
                || record.content.localizedCaseInsensitiveContains(keyword)
                || (record.negativePrompt?.localizedCaseInsensitiveContains(keyword) ?? false)
                || (record.sourceText?.localizedCaseInsensitiveContains(keyword) ?? false)
                || record.category.title.localizedCaseInsensitiveContains(keyword)
        }
    }
}
