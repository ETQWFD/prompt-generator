//
//  RecordDetailView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI

struct RecordDetailView: View {
    let recordID: UUID

    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var toast: ToastCenter
    @Environment(\.dismiss) private var dismiss

    @State private var showDeleteConfirm = false

    private var record: PromptRecord? {
        history.record(with: recordID)
    }

    var body: some View {
        Group {
            if let record {
                detail(record)
            } else {
                EmptyStateView(
                    title: "记录已不存在",
                    message: "这条记录可能已被删除。",
                    systemImage: "trash"
                )
            }
        }
        .background(AppBackground())
        .navigationTitle("提示语详情")
        .compactNavigationTitle()
        .toolbar {
            if let record {
                ToolbarItemGroup(placement: .primaryAction) {
                    Button {
                        history.toggleFavorite(record)
                    } label: {
                        Label(
                            record.isFavorite ? "取消收藏" : "收藏",
                            systemImage: record.isFavorite ? "star.fill" : "star"
                        )
                    }
                    .tint(record.isFavorite ? .orange : Brand.accent)

                    ShareLink(item: shareText(record), subject: Text(record.displayTitle)) {
                        Label("分享", systemImage: "square.and.arrow.up")
                    }

                    Menu {
                        Button {
                            Platform.copy(record.content)
                            toast.show("提示语已复制")
                        } label: {
                            Label("复制提示语", systemImage: "doc.on.doc")
                        }
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Label("删除记录", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .confirmationDialog("删除这条历史记录？", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                if let record {
                    history.delete(record)
                }
                dismiss()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("删除后无法恢复。")
        }
    }

    private func detail(_ record: PromptRecord) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                header(record)
                PromptResultCard(
                    title: "提示语",
                    content: record.content,
                    negative: record.negativePrompt
                )
                if let source = record.sourceText, !source.isEmpty {
                    PromptResultCard(title: "原始输入", content: source)
                }
                if let note = record.note, !note.isEmpty, note != record.content {
                    PromptResultCard(title: "完整分析", content: note)
                }
            }
            .padding(16)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
    }

    private func header(_ record: PromptRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Label(record.category.title, systemImage: record.category.systemImage)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Brand.accent)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Brand.accent.opacity(0.1), in: Capsule())
                Spacer()
                Text(record.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(record.displayTitle)
                .font(.title3.weight(.bold))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 14) {
                Text("\(record.content.count) 字符")
                if record.negativePrompt != nil {
                    Label("含负面提示词", systemImage: "exclamationmark.shield")
                        .foregroundStyle(.orange)
                }
                Spacer()
                if record.isFavorite {
                    Label("已收藏", systemImage: "star.fill")
                        .foregroundStyle(.orange)
                }
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }

    private func shareText(_ record: PromptRecord) -> String {
        var text = record.content
        if let negative = record.negativePrompt, !negative.isEmpty {
            text += "\n\n负面提示词：\n\(negative)"
        }
        text += "\n\n—— 来自「提示语生成器」"
        return text
    }
}
