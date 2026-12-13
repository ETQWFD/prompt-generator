//
//  HistoryView.swift
//  提示语生成器 (Prompt Generator)
//

import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var toast: ToastCenter

    @StateObject private var viewModel = HistoryViewModel()

    private var visibleRecords: [PromptRecord] {
        viewModel.filtered(history.records)
    }

    var body: some View {
        List {
            if visibleRecords.isEmpty {
                EmptyStateView(
                    title: history.records.isEmpty ? "还没有历史记录" : "没有找到匹配记录",
                    message: history.records.isEmpty
                        ? "生成、优化或翻译提示语后，会自动保存在这里。"
                        : "试试更短的关键词，或关闭「仅收藏」筛选。",
                    systemImage: history.records.isEmpty ? "clock" : "magnifyingglass"
                )
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                ForEach(visibleRecords) { record in
                    NavigationLink {
                        RecordDetailView(recordID: record.id)
                    } label: {
                        HistoryRow(record: record)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .padding(.vertical, 3)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            withAnimation { history.delete(record) }
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                        Button {
                            withAnimation { history.toggleFavorite(record) }
                        } label: {
                            Label(record.isFavorite ? "取消收藏" : "收藏", systemImage: record.isFavorite ? "star.slash" : "star")
                        }
                        .tint(.orange)
                    }
                    .contextMenu {
                        Button {
                            Platform.copy(record.content)
                            toast.show("提示语已复制")
                        } label: {
                            Label("复制提示语", systemImage: "doc.on.doc")
                        }
                        Button {
                            history.toggleFavorite(record)
                        } label: {
                            Label(record.isFavorite ? "取消收藏" : "收藏", systemImage: record.isFavorite ? "star.slash" : "star")
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .hideScrollBackground()
        .background(AppBackground())
        .searchable(text: $viewModel.searchText, prompt: "搜索标题、内容或分类")
        .navigationTitle("历史记录")
        .compactNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    withAnimation { viewModel.favoritesOnly.toggle() }
                } label: {
                    Label(
                        viewModel.favoritesOnly ? "显示全部" : "仅看收藏",
                        systemImage: viewModel.favoritesOnly ? "star.fill" : "star"
                    )
                }
                .tint(viewModel.favoritesOnly ? .orange : Brand.accent)
            }
        }
    }
}

private struct HistoryRow: View {
    let record: PromptRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                Label(record.category.shortTitle, systemImage: record.category.systemImage)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Brand.accent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Brand.accent.opacity(0.1), in: Capsule())

                if record.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }

                Spacer()

                Text(record.createdAt.formatted(.relative(presentation: .named)))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Text(record.displayTitle)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)

            Text(record.content)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            if let negative = record.negativePrompt, !negative.isEmpty {
                Label("含负面提示词", systemImage: "exclamationmark.shield")
                    .font(.caption2)
                    .foregroundStyle(.orange.opacity(0.8))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.05), lineWidth: 1)
        )
    }
}
