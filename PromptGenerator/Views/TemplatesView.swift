//
//  TemplatesView.swift
//  提示语生成器 (Prompt Generator)
//
//  提示词百宝箱：分类浏览、搜索、一键填入或复制。
//

import SwiftUI

struct TemplatesView: View {
    @EnvironmentObject private var toast: ToastCenter
    @Environment(\.dismiss) private var dismiss

    let isModal: Bool
    let onSelect: ((PromptTemplate) -> Void)?

    @State private var query: String = ""
    @State private var tab: LibraryTab

    init(isModal: Bool = false, startWithTechniques: Bool = false, onSelect: ((PromptTemplate) -> Void)? = nil) {
        self.isModal = isModal
        self.onSelect = onSelect
        _tab = State(initialValue: startWithTechniques ? .techniques : .templates)
    }

    var body: some View {
        if isModal {
            NavigationStack {
                content
            }
        } else {
            content
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            Picker("内容类型", selection: $tab) {
                ForEach(LibraryTab.allCases) { item in
                    Text(item.title).tag(item)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 4)

            if tab == .templates {
                templateList
            } else {
                techniqueList
            }
        }
        .background(AppBackground())
        .navigationTitle("提示词百宝箱")
        .compactNavigationTitle()
        .searchable(text: $query, prompt: searchPrompt)
        .toolbar {
            if isModal {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Text(tab == .templates ? "\(PromptLibrary.totalTemplateCount) 个模板" : "\(PromptLibrary.imageTechniques.count) 条技巧")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var searchPrompt: LocalizedStringKey {
        tab == .templates ? "搜索模板、场景或关键词" : "搜索生图技巧"
    }

    // MARK: - 模板列表

    private var templateList: some View {
        List {
            if filteredCategories.isEmpty {
                EmptyStateView(
                    title: "没有找到匹配模板",
                    message: "换个关键词试试，例如「海报」「小红书」「代码审查」",
                    systemImage: "magnifyingglass"
                )
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                ForEach(filteredCategories) { category in
                    Section {
                        ForEach(category.templates) { template in
                            Button {
                                handle(template)
                            } label: {
                                TemplateRow(template: template)
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .padding(.vertical, 4)
                        }
                    } header: {
                        CategoryHeader(category: category)
                    }
                }
            }
        }
        .listStyle(.plain)
        .hideScrollBackground()
    }

    private var filteredCategories: [TemplateCategory] {
        let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !keyword.isEmpty else { return PromptLibrary.categories }
        return PromptLibrary.categories.compactMap { category in
            let matched = category.templates.filter { template in
                template.title.localizedCaseInsensitiveContains(keyword)
                    || template.prompt.localizedCaseInsensitiveContains(keyword)
                    || template.tags.joined(separator: " ").localizedCaseInsensitiveContains(keyword)
                    || category.title.localizedCaseInsensitiveContains(keyword)
            }
            guard !matched.isEmpty else { return nil }
            return TemplateCategory(
                id: category.id,
                title: category.title,
                subtitle: category.subtitle,
                systemImage: category.systemImage,
                templates: matched
            )
        }
    }

    // MARK: - 技巧列表

    private var techniqueList: some View {
        List {
            if filteredTechniques.isEmpty {
                EmptyStateView(
                    title: "没有找到相关技巧",
                    message: "试试「光影」「构图」「负面提示词」等关键词",
                    systemImage: "lightbulb"
                )
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                Section {
                    ForEach(filteredTechniques) { item in
                        TechniqueRow(technique: item)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .padding(.vertical, 4)
                    }
                } header: {
                    Text("让画面更稳定、更可控的实战技巧")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textCase(nil)
                }
            }
        }
        .listStyle(.plain)
        .hideScrollBackground()
    }

    private var filteredTechniques: [ImageTechnique] {
        let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !keyword.isEmpty else { return PromptLibrary.imageTechniques }
        return PromptLibrary.imageTechniques.filter {
            $0.title.localizedCaseInsensitiveContains(keyword)
                || $0.detail.localizedCaseInsensitiveContains(keyword)
                || $0.tag.localizedCaseInsensitiveContains(keyword)
        }
    }

    // MARK: - 动作

    private func handle(_ template: PromptTemplate) {
        if let onSelect {
            onSelect(template)
            dismiss()
        } else {
            Platform.copy(template.prompt)
            toast.show("模板已复制，可直接粘贴使用")
        }
    }
}

private enum LibraryTab: String, CaseIterable, Identifiable {
    case templates
    case techniques

    var id: String { rawValue }
    var title: String { self == .templates ? "模板库" : "生图技巧" }
}

private struct CategoryHeader: View {
    let category: TemplateCategory

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: category.systemImage)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Brand.accent)
                .frame(width: 30, height: 30)
                .background(Brand.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(category.title)
                    .font(.subheadline.weight(.semibold))
                    .textCase(nil)
                Text(category.subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .textCase(nil)
            }
            Spacer()
            Text("\(category.templates.count)")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

private struct TemplateRow: View {
    let template: PromptTemplate

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(template.title)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Text(template.prompt)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            if !template.tags.isEmpty {
                HStack(spacing: 6) {
                    ForEach(template.tags, id: \.self) { tag in
                        Text(tag)
                            .font(.caption2)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Brand.accent.opacity(0.1), in: Capsule())
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.05), lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .contextMenu {
            Button {
                Platform.copy(template.prompt)
            } label: {
                Label("复制模板", systemImage: "doc.on.doc")
            }
        }
    }
}

private struct TechniqueRow: View {
    let technique: ImageTechnique

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(technique.title)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text(technique.tag)
                    .font(.caption2)
                    .foregroundStyle(Brand.accent)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Brand.accent.opacity(0.1), in: Capsule())
            }
            Text(technique.detail)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.05), lineWidth: 1)
        )
    }
}
