//
//  HistoryStore.swift
//  提示语生成器 (Prompt Generator)
//
//  历史记录仅保存在本机 Application Support 目录，不上传服务器。
//

import Foundation
import SwiftUI

@MainActor
final class HistoryStore: ObservableObject {
    @Published private(set) var records: [PromptRecord] = []
    @Published private(set) var storageError: String?

    private let fileManager = FileManager.default
    private let fileURL: URL
    private let maxRecords = 1_200

    init() {
        let fm = FileManager.default
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fm.temporaryDirectory
        let folder = base.appendingPathComponent("PromptGenerator", isDirectory: true)
        if !fm.fileExists(atPath: folder.path) {
            try? fm.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        fileURL = folder.appendingPathComponent("history.json")
        load()
    }

    // MARK: - 读取

    private func load() {
        guard fileManager.fileExists(atPath: fileURL.path) else { return }
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let decoded = try decoder.decode([PromptRecord].self, from: data)
            records = decoded.sorted { $0.createdAt > $1.createdAt }
            storageError = nil
        } catch {
            storageError = "历史记录读取失败：\(error.localizedDescription)"
            let backup = fileURL.deletingPathExtension().appendingPathExtension("corrupt.json")
            try? fileManager.removeItem(at: backup)
            try? fileManager.copyItem(at: fileURL, to: backup)
            records = []
        }
    }

    // MARK: - 写入

    private func persist() {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(records)
            try data.write(to: fileURL, options: [.atomic])
            #if os(iOS)
            try? fileManager.setAttributes(
                [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
                ofItemAtPath: fileURL.path
            )
            #endif
            storageError = nil
        } catch {
            storageError = "历史记录保存失败：\(error.localizedDescription)"
        }
    }

    // MARK: - 增删改查

    func add(_ record: PromptRecord) {
        records.insert(record, at: 0)
        trimIfNeeded()
        persist()
    }

    func update(_ record: PromptRecord) {
        guard let index = records.firstIndex(where: { $0.id == record.id }) else { return }
        records[index] = record
        persist()
    }

    func toggleFavorite(_ record: PromptRecord) {
        guard let index = records.firstIndex(where: { $0.id == record.id }) else { return }
        records[index].isFavorite.toggle()
        persist()
    }

    func delete(_ record: PromptRecord) {
        records.removeAll { $0.id == record.id }
        persist()
    }

    func delete(at offsets: IndexSet, in visibleRecords: [PromptRecord]) {
        let ids = offsets.map { visibleRecords[$0].id }
        records.removeAll { ids.contains($0.id) }
        persist()
    }

    func clearAll() {
        records.removeAll()
        persist()
    }

    func clearFavorites() {
        records.removeAll { $0.isFavorite }
        persist()
    }

    func record(with id: UUID) -> PromptRecord? {
        records.first { $0.id == id }
    }

    var favoriteCount: Int {
        records.filter { $0.isFavorite }.count
    }

    private func trimIfNeeded() {
        guard records.count > maxRecords else { return }
        var overflow = records.count - maxRecords
        var index = records.count - 1
        while overflow > 0 && index >= 0 {
            if !records[index].isFavorite {
                records.remove(at: index)
                overflow -= 1
            }
            index -= 1
        }
        if records.count > maxRecords {
            records.removeLast(records.count - maxRecords)
        }
    }
}
