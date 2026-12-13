//
//  PromptEngine.swift
//  提示语生成器 (Prompt Generator)
//
//  所有系统提示词、离线兜底逻辑与结果解析都集中在这里。
//  设计原则：保留用户原意、结构化输出、默认防畸形。
//

import Foundation

enum PromptEngine {

    // MARK: - 系统提示词

    static func generationSystem(mode: GenerateMode, style: PromptStyle) -> String {
        let styleLine: String
        if style == .none {
            styleLine = "根据需求自动判断最合适的视觉风格。"
        } else {
            styleLine = "统一使用「\(style.title)」风格，并给出对应的风格关键词。"
        }

        let modeLine: String
        switch mode {
        case .image:
            modeLine = "产出可直接用于文生图模型（Midjourney / Stable Diffusion / 即梦 / Nanobanana 等）的高质量提示词。"
        case .imageToImage:
            modeLine = "产出图生图改造提示词：明确保留项、替换项、风格与强度，避免改变原图核心主体。"
        case .video:
            modeLine = "产出视频生成提示词：包含主体动作、镜头运动、景别、光线、时长节奏与画面风格。"
        case .copywriting:
            modeLine = "产出文案写作提示词：明确角色、目标受众、语气、结构、字数与输出格式。"
        }

        return """
        你是一名资深 AI 提示词工程师，擅长把模糊的想法转化为专业、可复现、结构清晰的提示词。\(modeLine)\(styleLine)

        写作要求：
        1. 先理解用户的真实意图，不要凭空添加会改变主题的内容。
        2. 提示词必须具体：主体、动作、环境、构图、镜头、光线、色彩、材质、风格、画质逐项落实。
        3. 使用自然语言描述画面，再在末尾补充高价值英文质量词，例如：masterpiece, best quality, ultra detailed, 8k, sharp focus, natural lighting, professional composition。
        4. 不要输出解释、前言、标题或 Markdown 代码块，只输出最终提示词正文。
        5. 如涉及人物，必须写清正常的人体结构、自然五官与手部细节，避免畸形风险。
        6. 中文为主，英文关键词为辅；总长度控制在 120–320 字（词）之间。
        """
    }

    static func translationSystem(direction: TranslationDirection) -> String {
        switch direction {
        case .chineseToEnglish:
            return """
            你是专业的 AI 绘画提示词翻译。把用户的中文提示词翻译成自然、地道、可直接用于生图模型的英文提示词。

            规则：
            1. 只输出译文，不要解释、不要加引号、不要输出原文。
            2. 保留专业术语、参数、权重语法（如 (masterpiece:1.2)）、换行与标点结构。
            3. 艺术风格、镜头、光线、材质等术语使用行业通用表达。
            4. 不增删画面内容，不改变语义。
            """
        case .englishToChinese:
            return """
            你是专业的 AI 绘画提示词翻译。把用户的英文提示词翻译成通顺、准确、可直接使用的简体中文提示词。

            规则：
            1. 只输出译文，不要解释、不要加引号、不要输出原文。
            2. 保留专业术语的准确含义、权重语法、参数与换行结构。
            3. 质量词（masterpiece、best quality、8k 等）可保留英文原词，避免翻译后失去模型识别效果。
            4. 不增删画面内容，不改变语义。
            """
        }
    }

    static func reasoningSystem(mode: ReasoningMode) -> String {
        switch mode {
        case .reverse:
            return """
            你是一名逆向提示词工程师。用户会描述最终想要的结果，你需要反推出能够稳定生成该结果的提示词。

            输出要求：
            1. 先输出「【反推提示语】」标记，再输出完整提示词正文。
            2. 提示词需覆盖：主体、动作、环境、构图、镜头、光线、色彩、材质、风格、画质。
            3. 再输出「【关键要素】」标记，用 3–6 条短句说明哪些词决定了目标效果。
            4. 最后输出「【负面提示词】」标记，给出防畸形、防崩坏的英文负面词。
            5. 不要输出多余寒暄。
            """
        case .forward:
            return """
            你是一名提示词效果分析师。用户会给出提示词，你需要正向推导它最可能生成的结果，帮助用户预判效果与风险。

            输出要求：
            1. 先输出「【预期画面】」标记，用 100–200 字客观描述最可能的画面。
            2. 再输出「【可能偏差】」标记，指出 2–4 个容易出现的偏差或崩坏风险。
            3. 最后输出「【改进建议】」标记，给出 2–4 条可执行的改写建议。
            4. 不要假装你已经看到图片，使用「大概率」「可能」等审慎表达。
            """
        }
    }

    static func optimizationSystem(directions: [OptimizeDirection], addNegative: Bool) -> String {
        let directionText = directions.isEmpty
            ? "在保留原意的前提下全面提升提示词质量"
            : directions.map(\.instruction).joined(separator: "；")

        let negativeLine = addNegative
            ? "必须补充一份英文负面提示词，覆盖低质量、解剖结构错误、手部畸形、五官扭曲、多余肢体、模糊、水印等问题。"
            : "不需要额外输出负面提示词。"

        return """
        你是一名顶级的 AI 提示词优化专家，擅长在不改变用户原意的前提下，把普通提示词升级为高稳定、高画质的专业提示词。

        优化方向：\(directionText)。
        \(negativeLine)

        硬性约束：
        1. 绝对保留原提示词的主体、动作、场景、风格与核心语义，不得替换主题。
        2. 只做补充与精炼：画质、细节、构图、光影、镜头、材质、色彩、氛围。
        3. 人物必须写清正常人体比例、自然五官、完整手指，主动规避畸形、崩坏、扭曲。
        4. 输出必须严格使用以下三个标记，顺序不可变：

        【优化后提示语】
        （完整优化后的提示词，中文为主，末尾附英文质量词）

        【负面提示词】
        （英文逗号分隔的 negative prompt）

        【优化说明】
        - 一句话说明改了什么
        - 一句话说明为什么这样改

        不要输出其他任何内容。
        """
    }

    static func imageSystem() -> String {
        """
        你是一名多模态图像分析师与 AI 提示词工程师。用户提供一张图片，以及系统视觉框架识别出的标签和文字，你需要生成能够复现这张图片的提示词。

        要求：
        1. 先输出「【画面描述】」标记，用 80–150 字客观描述主体、场景、构图、光线、色彩与风格。
        2. 再输出「【生成提示语】」标记，输出可直接用于文生图模型的完整提示词，中文描述 + 英文质量词。
        3. 最后输出「【负面提示词】」标记，给出防畸形、防崩坏的英文负面词。
        4. 不要编造图片中不存在的关键主体；不确定的细节用「疑似」「约」表达。
        5. 不要输出寒暄或额外解释。
        """
    }

    // MARK: - 离线兜底

    static func localGeneration(input: String, mode: GenerateMode, style: PromptStyle) -> String {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }

        let styleWords: String
        switch style {
        case .none: styleWords = "自然协调的视觉风格"
        case .realistic: styleWords = "写实摄影风格，真实质感"
        case .illustration: styleWords = "精致插画风格，线条干净"
        case .cinematic: styleWords = "电影感画面，叙事性光影"
        case .cg3d: styleWords = "3D 渲染风格，octane render 质感"
        case .minimalist: styleWords = "极简构图，大量留白"
        case .retro: styleWords = "复古胶片风格，细腻颗粒感"
        }

        switch mode {
        case .image, .imageToImage:
            return "\(trimmed)，\(styleWords)，主体清晰突出，构图讲究，画面层次分明，光线自然且有方向感，色彩统一，材质细节真实，超高清画质，8k, masterpiece, best quality, ultra detailed, sharp focus, professional composition, natural lighting"
        case .video:
            return "\(trimmed)，\(styleWords)，镜头运动平稳，主体动作自然连贯，景别与机位有变化，光线氛围统一，画面稳定无闪烁，cinematic lighting, smooth camera movement, 4k, high detail"
        case .copywriting:
            return "请以专业内容创作者的身份完成以下任务：\(trimmed)。要求结构清晰、语气自然、有具体细节与行动号召，避免空话套话，输出可直接使用的中文文案。"
        }
    }

    static func localOptimize(
        prompt: String,
        directions: [OptimizeDirection],
        style: PromptStyle
    ) -> (optimized: String, negative: String, notes: String) {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return ("", defaultNegative(for: style), "") }

        var additions: [String] = []
        let selected = directions.isEmpty ? OptimizeDirection.allCases : directions
        for direction in selected {
            switch direction {
            case .quality:
                additions.append("超高清画质，8k resolution, ultra detailed, sharp focus, high dynamic range")
            case .detail:
                additions.append("材质纹理清晰，微小细节丰富，皮肤与织物质感真实，intricate details, fine texture")
            case .composition:
                additions.append("三分法构图，主体位于视觉焦点，前景中景背景层次分明，professional composition, balanced framing")
            case .lighting:
                additions.append("自然光影，光源方向明确，明暗过渡柔和，氛围统一，cinematic lighting, volumetric light")
            case .consistency:
                additions.append("风格统一，色彩协调，术语一致，无冲突描述")
            case .style:
                additions.append("明确艺术风格，保持视觉语言一致，coherent art style")
            }
        }

        let body = trimmed.hasSuffix("。") || trimmed.hasSuffix("，") ? String(trimmed.dropLast()) : trimmed
        let optimized = "\(body)，\(additions.joined(separator: "，"))，masterpiece, best quality, ultra detailed, 8k, professional photography"
        let notes = "已在保留原意的前提下补充画质、细节、构图与光影描述；未改变主体、动作与场景。离线优化不含 AI 语义重写，配置 API Key 后可获得更精细的结果。"
        return (optimized, defaultNegative(for: style), notes)
    }

    static func defaultNegative(for style: PromptStyle) -> String {
        var base = "lowres, bad anatomy, bad hands, extra fingers, missing fingers, deformed hands, distorted face, asymmetric eyes, blurry, noise, jpeg artifacts, watermark, signature, text, logo, cropped, out of frame, extra limbs, missing limbs, mutated hands, poorly drawn face, disfigured, cloned face, bad proportions, long neck, extra arms, extra legs, floating limbs, disconnected limbs, fused fingers, too many fingers, ugly, oversaturated, oversharpened"
        switch style {
        case .realistic:
            base += ", plastic skin, waxy skin, over-smoothed skin, unnatural skin texture"
        case .illustration:
            base += ", off-model, inconsistent line art, messy strokes"
        case .cg3d:
            base += ", low poly, flat shading, broken topology"
        case .cinematic:
            base += ", flat lighting, amateur composition, soap opera effect"
        case .retro:
            base += ", digital noise, over-clean image, wrong film grain"
        case .minimalist:
            base += ", cluttered background, visual noise"
        case .none:
            break
        }
        return base
    }

    // MARK: - 结果解析

    struct OptimizationResult {
        let optimized: String
        let negative: String
        let notes: String
    }

    static func parseOptimization(_ raw: String, style: PromptStyle) -> OptimizationResult {
        let optimized = section(
            in: raw,
            start: "【优化后提示语】",
            ends: ["【负面提示词】", "【优化说明】"]
        )
        let negative = section(
            in: raw,
            start: "【负面提示词】",
            ends: ["【优化说明】", "【优化后提示语】"]
        )
        let notes = section(
            in: raw,
            start: "【优化说明】",
            ends: ["【优化后提示语】", "【负面提示词】"]
        )

        let fallback = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return OptimizationResult(
            optimized: optimized?.trimmingCharacters(in: .whitespacesAndNewlines) ?? fallback,
            negative: negative?.trimmingCharacters(in: .whitespacesAndNewlines) ?? defaultNegative(for: style),
            notes: notes?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "已按所选方向完成优化。"
        )
    }

    static func parseImageResult(_ raw: String) -> (description: String, prompt: String, negative: String) {
        let description = section(
            in: raw,
            start: "【画面描述】",
            ends: ["【生成提示语】", "【负面提示词】"]
        )
        let prompt = section(
            in: raw,
            start: "【生成提示语】",
            ends: ["【负面提示词】", "【画面描述】"]
        )
        let negative = section(
            in: raw,
            start: "【负面提示词】",
            ends: ["【生成提示语】", "【画面描述】"]
        )
        let fallback = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return (
            description?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            prompt?.trimmingCharacters(in: .whitespacesAndNewlines) ?? fallback,
            negative?.trimmingCharacters(in: .whitespacesAndNewlines) ?? defaultNegative(for: .none)
        )
    }

    private static func section(in text: String, start: String, ends: [String]) -> String? {
        guard let startRange = text.range(of: start) else { return nil }
        let tail = text[startRange.upperBound...]
        var endIndex = tail.endIndex
        for marker in ends {
            if let range = tail.range(of: marker), range.lowerBound < endIndex {
                endIndex = range.lowerBound
            }
        }
        let value = String(tail[..<endIndex]).trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    /// 通用分段解析：按标记顺序返回「标题 + 内容」，供推理结果等结构化展示使用。
    static func sections(_ raw: String, markers: [String]) -> [(title: String, content: String)] {
        guard !markers.isEmpty else { return [] }
        var output: [(String, String)] = []
        for marker in markers {
            guard let startRange = raw.range(of: marker) else { continue }
            let tail = raw[startRange.upperBound...]
            var endIndex = tail.endIndex
            for next in markers where next != marker {
                if let range = tail.range(of: next), range.lowerBound < endIndex {
                    endIndex = range.lowerBound
                }
            }
            let content = String(tail[..<endIndex]).trimmingCharacters(in: .whitespacesAndNewlines)
            if !content.isEmpty {
                output.append((marker.replacingOccurrences(of: "【", with: "").replacingOccurrences(of: "】", with: ""), content))
            }
        }
        return output
    }

    // MARK: - 本地图片兜底

    static func localImagePrompt(labels: [String], recognizedText: [String]) -> (description: String, prompt: String, negative: String) {
        let labelText = labels.prefix(8).joined(separator: "、")
        let textPart = recognizedText.prefix(6).joined(separator: "；")

        var description = "图片主体疑似包含：\(labelText.isEmpty ? "日常场景" : labelText)。"
        if !textPart.isEmpty {
            description += "画面中识别到文字：\(textPart)。"
        }
        description += "构图与光线需要结合原图进一步确认。"

        var prompt = "一张关于\(labelText.isEmpty ? "日常场景" : labelText)的高质量照片"
        if !textPart.isEmpty {
            prompt += "，画面中包含文字「\(textPart)」"
        }
        prompt += "，主体清晰，构图自然，光线柔和，色彩协调，细节丰富，超高清画质，8k, masterpiece, best quality, ultra detailed, sharp focus, natural lighting"

        return (description, prompt, defaultNegative(for: .realistic))
    }

    // MARK: - 文案辅助

    static func recordTitle(from input: String, category: PromptCategory) -> String {
        let cleaned = input
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\n", with: " ")
        let prefix = String(cleaned.prefix(22))
        return prefix.isEmpty ? "\(category.title)记录" : prefix
    }

    static func cleanedOutput(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let prefixes = ["提示词：", "提示语：", "优化后的提示词：", "Prompt:"]
        for prefix in prefixes where text.hasPrefix(prefix) {
            text = String(text.dropFirst(prefix.count)).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return text
    }
}
