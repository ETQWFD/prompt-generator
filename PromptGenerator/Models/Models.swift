//
//  Models.swift
//  提示语生成器 (Prompt Generator)
//
//  MIT License · Copyright (c) 2026 龙腾OS (ETQWFD)
//

import Foundation

enum AppConfig {
    static let defaultBaseURL = "https://ark.cn-beijing.volces.com/api/v3/chat/completions"
    static let repository = "ETQWFD/prompt-generator"
}

enum AppLinks {
    static let repository = URL(string: "https://github.com/ETQWFD/prompt-generator") ?? URL(fileURLWithPath: "/")
    static let releases = URL(string: "https://github.com/ETQWFD/prompt-generator/releases") ?? URL(fileURLWithPath: "/")
    static let releasesAPI = URL(string: "https://api.github.com/repos/ETQWFD/prompt-generator/releases/latest") ?? URL(fileURLWithPath: "/")
}

// MARK: - 提示语分类

enum PromptCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case generation
    case optimization
    case translation
    case reverse
    case forward
    case image

    var id: String { rawValue }

    var title: String {
        switch self {
        case .generation: return "AI 生成"
        case .optimization: return "提示语优化"
        case .translation: return "中英互译"
        case .reverse: return "反推提示语"
        case .forward: return "正向预判"
        case .image: return "图片生成提示语"
        }
    }

    var shortTitle: String {
        switch self {
        case .generation: return "生成"
        case .optimization: return "优化"
        case .translation: return "翻译"
        case .reverse: return "反推"
        case .forward: return "预判"
        case .image: return "识图"
        }
    }

    var systemImage: String {
        switch self {
        case .generation: return "sparkles"
        case .optimization: return "wand.and.stars"
        case .translation: return "character.book.closed.fill"
        case .reverse: return "arrow.uturn.backward.circle.fill"
        case .forward: return "arrow.uturn.forward.circle.fill"
        case .image: return "photo.badge.magnifyingglass"
        }
    }
}

// MARK: - 历史记录

struct PromptRecord: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var content: String
    var negativePrompt: String?
    var sourceText: String?
    var category: PromptCategory
    var createdAt: Date
    var isFavorite: Bool
    var note: String?

    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        negativePrompt: String? = nil,
        sourceText: String? = nil,
        category: PromptCategory,
        createdAt: Date = Date(),
        isFavorite: Bool = false,
        note: String? = nil
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.negativePrompt = negativePrompt
        self.sourceText = sourceText
        self.category = category
        self.createdAt = createdAt
        self.isFavorite = isFavorite
        self.note = note
    }

    var displayTitle: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? String(content.prefix(24)) : trimmed
    }
}

// MARK: - AI 模型

struct AIModel: Identifiable, Hashable {
    let id: String
    let name: String
    let detail: String
    let supportsVision: Bool

    static let presets: [AIModel] = [
        AIModel(
            id: "doubao-seed-1-6-250615",
            name: "Doubao Seed 1.6",
            detail: "旗舰多模态模型，适合提示词创作与图片理解",
            supportsVision: true
        ),
        AIModel(
            id: "doubao-seed-1-6-flash-250615",
            name: "Doubao Seed 1.6 Flash",
            detail: "轻量快速版本，响应更快、成本更低",
            supportsVision: true
        ),
        AIModel(
            id: "doubao-1-5-pro-32k-250115",
            name: "Doubao 1.5 Pro 32K",
            detail: "长上下文文本模型，适合长提示词与翻译",
            supportsVision: false
        )
    ]
}

// MARK: - 生成模式

enum GenerateMode: String, CaseIterable, Identifiable, Codable, Hashable {
    case image
    case imageToImage
    case video
    case copywriting

    var id: String { rawValue }

    var title: String {
        switch self {
        case .image: return "文生图"
        case .imageToImage: return "图生图"
        case .video: return "视频生成"
        case .copywriting: return "文案写作"
        }
    }

    var systemImage: String {
        switch self {
        case .image: return "photo.artframe"
        case .imageToImage: return "photo.on.rectangle.angled"
        case .video: return "video.fill"
        case .copywriting: return "text.alignleft"
        }
    }

    var hint: String {
        switch self {
        case .image:
            return "描述你脑海中的画面，例如：雨夜的东京街头，霓虹灯倒映在积水里，电影感"
        case .imageToImage:
            return "描述参考图的改造方向，例如：保留人物姿态，把背景换成赛博朋克城市，冷色调"
        case .video:
            return "描述镜头内容与运动，例如：航拍雪山日出，镜头缓慢推进，金色光线穿过云层"
        case .copywriting:
            return "描述写作目标，例如：为咖啡品牌写一条小红书种草文案，轻松真诚，带 3 个卖点"
        }
    }
}

// MARK: - 风格

enum PromptStyle: String, CaseIterable, Identifiable, Codable, Hashable {
    case none
    case realistic
    case illustration
    case cinematic
    case cg3d
    case minimalist
    case retro

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: return "自动"
        case .realistic: return "写实摄影"
        case .illustration: return "插画"
        case .cinematic: return "电影感"
        case .cg3d: return "3D / CG"
        case .minimalist: return "极简"
        case .retro: return "复古胶片"
        }
    }
}

// MARK: - 优化方向

enum OptimizeDirection: String, CaseIterable, Identifiable, Codable, Hashable {
    case quality
    case detail
    case composition
    case lighting
    case consistency
    case style

    var id: String { rawValue }

    var title: String {
        switch self {
        case .quality: return "提升画质"
        case .detail: return "增加细节"
        case .composition: return "增强构图"
        case .lighting: return "光影氛围"
        case .consistency: return "风格统一"
        case .style: return "指定风格"
        }
    }

    var systemImage: String {
        switch self {
        case .quality: return "sparkle.magnifyingglass"
        case .detail: return "text.magnifyingglass"
        case .composition: return "rectangle.third.divided.by.diagonal"
        case .lighting: return "sun.max.fill"
        case .consistency: return "circle.grid.cross"
        case .style: return "paintpalette.fill"
        }
    }

    var instruction: String {
        switch self {
        case .quality: return "补充清晰度、分辨率、镜头与渲染质量描述"
        case .detail: return "补充材质、纹理、微小的环境与人物细节"
        case .composition: return "补充景别、机位、主体位置与画面层次"
        case .lighting: return "补充光源方向、色温、明暗对比与氛围"
        case .consistency: return "统一术语、风格与画质要求，去除互相冲突的描述"
        case .style: return "明确艺术风格与参考流派，保持风格一致性"
        }
    }
}

// MARK: - 翻译方向

enum TranslationDirection: String, CaseIterable, Identifiable, Hashable {
    case chineseToEnglish
    case englishToChinese

    var id: String { rawValue }

    var title: String {
        switch self {
        case .chineseToEnglish: return "中 → 英"
        case .englishToChinese: return "英 → 中"
        }
    }

    var placeholder: String {
        switch self {
        case .chineseToEnglish: return "粘贴中文提示语，翻译结果保留专业术语与原有格式"
        case .englishToChinese: return "Paste an English prompt. The translation keeps terminology and formatting."
        }
    }
}

// MARK: - 推理模式

enum ReasoningMode: String, CaseIterable, Identifiable, Hashable {
    case reverse
    case forward

    var id: String { rawValue }

    var title: String {
        switch self {
        case .reverse: return "反推提示语"
        case .forward: return "正向预判"
        }
    }

    var systemImage: String {
        switch self {
        case .reverse: return "arrow.uturn.backward"
        case .forward: return "arrow.uturn.forward"
        }
    }

    var summary: String {
        switch self {
        case .reverse:
            return "描述你最终想要的结果，AI 反推出能够生成它的提示语。"
        case .forward:
            return "输入现有提示语，AI 推导可能得到的画面与效果，提前发现风险。"
        }
    }

    var placeholder: String {
        switch self {
        case .reverse:
            return "例如：一张雨夜霓虹街头的人像，35mm 胶片质感，蓝紫色调，人物回头看向镜头"
        case .forward:
            return "粘贴你准备使用的提示语，AI 将描述它最可能生成的结果"
        }
    }
}

// MARK: - 外观

enum AppAppearance: String, CaseIterable, Identifiable, Hashable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "跟随系统"
        case .light: return "浅色"
        case .dark: return "深色"
        }
    }

    var systemImage: String {
        switch self {
        case .system: return "circle.leverage"
        case .light: return "sun.max"
        case .dark: return "moon"
        }
    }
}

// MARK: - 模板库

struct PromptTemplate: Identifiable, Hashable {
    let id: UUID
    let title: String
    let prompt: String
    let tags: [String]

    init(id: UUID = UUID(), title: String, prompt: String, tags: [String] = []) {
        self.id = id
        self.title = title
        self.prompt = prompt
        self.tags = tags
    }
}

struct TemplateCategory: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let systemImage: String
    let templates: [PromptTemplate]
}

struct ImageTechnique: Identifiable, Hashable {
    let id: UUID
    let title: String
    let detail: String
    let tag: String

    init(id: UUID = UUID(), title: String, detail: String, tag: String) {
        self.id = id
        self.title = title
        self.detail = detail
        self.tag = tag
    }
}

// MARK: - 版本更新

private struct ReleaseAsset: Decodable {
    let name: String
    let browserDownloadURL: URL

    enum CodingKeys: String, CodingKey {
        case name
        case browserDownloadURL = "browser_download_url"
    }
}

struct UpdateRelease: Identifiable, Decodable, Equatable {
    let tagName: String
    let name: String
    let body: String
    let htmlURL: URL
    let publishedAt: Date?
    let downloadURL: URL?

    var id: String { tagName }

    var version: String {
        tagName.hasPrefix("v") || tagName.hasPrefix("V")
            ? String(tagName.dropFirst())
            : tagName
    }

    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
        case name
        case body
        case htmlURL = "html_url"
        case publishedAt = "published_at"
        case assets
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        tagName = try container.decode(String.self, forKey: .tagName)
        name = (try? container.decode(String.self, forKey: .name)) ?? tagName
        body = (try? container.decode(String.self, forKey: .body)) ?? ""
        htmlURL = try container.decode(URL.self, forKey: .htmlURL)
        let published = try? container.decode(String.self, forKey: .publishedAt)
        publishedAt = UpdateRelease.parseDate(published)

        let assets = (try? container.decode([ReleaseAsset].self, forKey: .assets)) ?? []
        let preferred = assets.first { $0.name.lowercased().hasSuffix(".ipa") }
            ?? assets.first { $0.name.lowercased().hasSuffix(".zip") }
            ?? assets.first
        downloadURL = preferred?.browserDownloadURL
    }

    init(tagName: String, name: String, body: String, htmlURL: URL, publishedAt: Date?, downloadURL: URL?) {
        self.tagName = tagName
        self.name = name
        self.body = body
        self.htmlURL = htmlURL
        self.publishedAt = publishedAt
        self.downloadURL = downloadURL
    }

    static func parseDate(_ value: String?) -> Date? {
        guard let value else { return nil }
        let withFraction = ISO8601DateFormatter()
        withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = withFraction.date(from: value) { return date }
        let plain = ISO8601DateFormatter()
        plain.formatOptions = [.withInternetDateTime]
        return plain.date(from: value)
    }

    var preferredURL: URL { downloadURL ?? htmlURL }
}
