# 提示语生成器 · Prompt Generator

[![Platform](https://img.shields.io/badge/Platform-iOS%2016%2B%20%7C%20macOS%2013%2B-blue)](https://github.com/ETQWFD/prompt-generator)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange)](https://swift.org)
[![SwiftUI](https://img.shields.io/badge/UI-100%25%20SwiftUI-purple)](https://developer.apple.com/xcode/swiftui/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Release](https://img.shields.io/github/v/release/ETQWFD/prompt-generator?include_prereleases&sort=semver)](https://github.com/ETQWFD/prompt-generator/releases)
[![Build](https://github.com/ETQWFD/prompt-generator/actions/workflows/ci.yml/badge.svg)](https://github.com/ETQWFD/prompt-generator/actions/workflows/ci.yml)

[简体中文](#简体中文) · [English](#english)

<img src="docs/images/icon.png" width="120" alt="App Icon">

> 把模糊的想法，变成专业、可复现、可直接使用的 AI 提示语。

**提示语生成器**是一款完全使用 SwiftUI 开发的开源 iOS / macOS 应用。它接入火山引擎方舟（豆包大模型），提供提示语生成、中英互译、正反推理、图片反推提示语、提示语优化与本地历史管理，全程遵循 Apple Human Interface Guidelines，无任何第三方 UI 依赖。

---

## 简体中文

### 功能特性

| 模块 | 能力 |
| --- | --- |
| AI 生成提示语 | 输入需求，豆包大模型生成专业提示语，支持 SSE 流式输出（打字机效果） |
| 中英互译 | 中文 ↔ 英文提示语互译，保留专业术语、权重语法与换行格式 |
| 反推提示语 | 描述最终想要的结果，AI 反推出能生成它的提示语与关键要素 |
| 正向预判 | 输入现有提示语，推导可能生成的画面、偏差风险与改进建议 |
| 图片生成提示语 | 相册选择 / 相机拍摄；系统 Vision 识别场景与文字，多模态 AI 生成可复现该图的提示语 |
| 提示语优化 | 保留原意，增强画质、细节、构图与光影；自动补充负面提示词，降低人物畸形与崩坏概率；原文/优化文对比 |
| 提示词百宝箱 | 23 个分类、123 个精选模板、24 条生图实战技巧，支持搜索与一键填入 |
| 历史记录 | 本地 JSON 持久化，支持搜索、收藏、侧滑删除、详情查看与分享 |
| 一键复制 / 分享 | 系统剪贴板与原生 ShareLink 分享面板 |
| 外观 | 跟随系统 / 浅色 / 深色，自动适配深色模式 |
| 设置 | API Key、Base URL、默认模型、自定义接入点、清除历史与缓存 |
| 自动更新 | GitHub Releases API + SemVer 比较，启动检查 / 手动检查，原生 Alert 引导更新 |

### 界面预览（截图占位）

> 以下为 UI 设计预览图；正式上架前建议替换为 iPhone / iPad / Mac 实机截图。

| 生成 | 优化 | 识图 | 历史 |
| --- | --- | --- | --- |
| <img src="docs/screenshots/generate.png" width="180"> | <img src="docs/screenshots/optimize.png" width="180"> | <img src="docs/screenshots/image.png" width="180"> | <img src="docs/screenshots/history.png" width="180"> |

### 技术栈与架构

- **UI**：100% SwiftUI，`NavigationStack` + `TabView`，原生 Alert / ConfirmationDialog / ProgressView / ShareLink / PhotosPicker
- **架构**：MVVM。View → ViewModel → Service → 远端 API / 本地存储
- **并发**：Swift Concurrency（`async/await`、`AsyncThrowingStream`、`Task`）
- **网络**：`URLSession` 原生实现，SSE 流式解析，指数退避重试与超时控制
- **安全**：API Key 存入 Keychain（`kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`），不写入 UserDefaults
- **图像**：Vision（`VNClassifyImageRequest` + `VNRecognizeTextRequest`）+ 豆包多模态
- **存储**：Application Support 下 JSON 文件，原子写入，损坏自动备份
- **依赖**：0 个第三方库

```
┌─────────────┐      ┌──────────────┐      ┌────────────────────┐
│   Views     │ ───▶ │  ViewModels  │ ───▶ │      Services      │
│  SwiftUI    │      │  Observable  │      │ Doubao / Vision    │
└─────────────┘      └──────────────┘      │ Keychain / History │
       ▲                    │              │ UpdateChecker      │
       └──── @Published ◀───┘              └─────────┬──────────┘
                                                     │
                                     火山方舟 API / GitHub API
```

### 环境要求

| 项目 | 要求 |
| --- | --- |
| Xcode | 15.0 及以上（推荐 15.4+） |
| iOS | 16.0+ |
| macOS | 13.0+ |
| Swift | 5.9 |
| 设备 | iPhone / iPad / Mac |
| 账号 | 火山引擎账号与方舟 API Key |

### 快速开始

```bash
git clone https://github.com/ETQWFD/prompt-generator.git
cd prompt-generator
open PromptGenerator.xcodeproj
```

1. 在 Xcode 中选择 `PromptGenerator` Target。
2. 打开 **Signing & Capabilities**，选择你的开发团队（个人开发者可选 Personal Team）。
3. 选择 iPhone 模拟器或真机运行；macOS 选择 `My Mac`。
4. 首次运行后进入 **我的 → 设置** 配置 API Key。

命令行构建（无需签名）：

```bash
# iOS 模拟器
xcodebuild -project PromptGenerator.xcodeproj \
  -scheme PromptGenerator \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build

# macOS
xcodebuild -project PromptGenerator.xcodeproj \
  -scheme PromptGenerator \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO build
```

### 配置豆包（火山方舟）API

1. 访问 [火山方舟控制台](https://console.volcengine.com/ark)，完成实名认证并开通模型服务。
2. 在 **API Key 管理** 中创建 Key。
3. 在 App 的 **我的 → 设置 → 火山方舟 API** 中：
   - 粘贴 API Key，点击「保存 API Key」；
   - Base URL 保持默认：`https://ark.cn-beijing.volces.com/api/v3/chat/completions`；
   - 选择默认模型，或填写自定义接入点 ID（`ep-xxxxxxxx`）；
   - 点击「验证连接」，成功后即可使用全部 AI 功能。
4. API Key 只保存在本机 Keychain，不会同步到 iCloud，也不会上传到本仓库或任何第三方服务器。

> 默认模型：`doubao-seed-1-6-250615`（多模态）、`doubao-seed-1-6-flash-250615`（快速）、`doubao-1-5-pro-32k-250115`（长文本）。模型 ID 可能随平台调整，可在设置中填写自定义接入点。

更完整的请求示例、SSE 格式与错误码说明见 [docs/API.md](docs/API.md)。

### 目录结构

```
prompt-generator/
├── PromptGenerator.xcodeproj/          # Xcode 工程（含共享 Scheme）
├── PromptGenerator/
│   ├── App/
│   │   ├── PromptGeneratorApp.swift    # App 入口、依赖注入、外观
│   │   └── RootView.swift              # TabView + NavigationStack + Toast/更新弹窗
│   ├── Models/
│   │   └── Models.swift                # 记录、模型、模板、版本等数据模型
│   ├── Data/
│   │   └── PromptTemplates.swift       # 23 分类 / 123 模板 / 24 条生图技巧
│   ├── Services/
│   │   ├── DoubaoService.swift         # 方舟 API、SSE、重试、多模态
│   │   ├── PromptEngine.swift          # 系统提示词、离线兜底、结果解析
│   │   ├── KeychainStore.swift         # Keychain 读写
│   │   ├── SettingsStore.swift         # 设置与模型选择
│   │   ├── HistoryStore.swift          # 本地历史 JSON 持久化
│   │   ├── UpdateChecker.swift         # GitHub Releases + SemVer
│   │   ├── VisionAnalyzer.swift        # Vision 场景分类与 OCR
│   │   └── Platform.swift              # iOS/macOS 平台适配
│   ├── ViewModels/
│   │   ├── GenerateViewModel.swift
│   │   ├── OptimizeViewModel.swift
│   │   ├── TranslateViewModel.swift
│   │   ├── ReasoningViewModel.swift
│   │   ├── ImageScanViewModel.swift
│   │   └── HistoryViewModel.swift
│   ├── Views/
│   │   ├── GenerateView.swift          # 生成
│   │   ├── OptimizeView.swift          # 优化与对比
│   │   ├── ImageScanView.swift         # 相册 / 相机 / 识图
│   │   ├── TranslateView.swift         # 中英互译
│   │   ├── ReasoningView.swift         # 正反推理
│   │   ├── TemplatesView.swift         # 提示词百宝箱
│   │   ├── HistoryView.swift           # 历史列表
│   │   ├── RecordDetailView.swift      # 记录详情
│   │   ├── SettingsView.swift          # 设置
│   │   ├── ProfileView.swift           # 我的
│   │   ├── ToolsView.swift             # 工具箱
│   │   └── Components.swift            # 毛玻璃卡片、Toast、按钮等
│   └── Resources/
│       ├── Assets.xcassets             # AppIcon / AccentColor
│       └── PrivacyInfo.xcprivacy        # 隐私清单
├── docs/
│   ├── API.md                          # 豆包 API 接入说明
│   ├── ARCHITECTURE.md                 # 架构与关键设计
│   ├── images/icon.png
│   └── screenshots/                    # 截图占位
├── scripts/setup_github.sh             # 仓库初始化与上传脚本
├── .github/workflows/ci.yml            # iOS / macOS 构建 CI
├── README.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
└── .gitignore
```

### 自动更新

App 启动时（可在设置中关闭）或手动点击「检查更新」时，会请求：

```
GET https://api.github.com/repos/ETQWFD/prompt-generator/releases/latest
```

比较 `tag_name` 与 `CFBundleShortVersionString` 的语义化版本；若远端更新，使用原生 `Alert` 提示，并跳转 Release 中的 `.ipa` / `.zip` 资产或 GitHub Release 页面。发布新版本：

```bash
git tag v1.1.0
git push origin v1.1.0
gh release create v1.1.0 ./build/PromptGenerator.ipa \
  --title "v1.1.0" \
  --notes-file CHANGELOG.md
```

上架 App Store 后，可将 `UpdateChecker` 中的下载地址替换为 App Store 链接。

### 隐私与安全

- 不收集、不上传任何个人数据；无统计 SDK、无广告 SDK。
- API Key 仅存 Keychain；历史记录仅存本机 Application Support。
- 图片仅在用户主动点击分析时，压缩后发送给用户配置的多模态模型。
- 所有网络请求直连用户填写的 Base URL，不经过任何中转服务器。
- 包含 `PrivacyInfo.xcprivacy` 隐私清单，适配 App Store 审核要求。

### 提示词库说明

内置模板为项目原创整理，覆盖文生图、图生图、摄影、电商、品牌、海报、UI、建筑、插画、3D、短视频、自媒体、写作、报告、英语、编程、职场、金融、教育、生活、游戏、音乐、提示词工程等 23 个分类。

产品思路参考了以下优秀开源项目与社区（仅作方向启发，未复制其代码或数据）：

- [linshenkx/prompt-optimizer](https://github.com/linshenkx/prompt-optimizer)：提示词优化交互
- [aishort.top](https://www.aishort.top/)：通用提示词分类组织
- [aiwind.org](https://www.aiwind.org/)：AI 生图提示词与技巧

模板库可持续扩充：编辑 `PromptTemplates.swift` 即可新增分类、模板与技巧，无需改动 UI。

### Roadmap

- [ ] iCloud 同步历史记录（可选开关）
- [ ] 提示词版本对比与差异高亮
- [ ] 自定义模板导入 / 导出（JSON）
- [ ] 多模型供应商适配（OpenAI 兼容协议）
- [ ] iPad 多窗口与拖拽
- [ ] 单元测试与 UI 测试覆盖

### 贡献

欢迎提交 Issue 与 Pull Request。请先阅读 [CONTRIBUTING.md](CONTRIBUTING.md)。所有提交需通过 CI 的 iOS / macOS 构建。

### 许可证

本项目使用 [MIT License](LICENSE)。Copyright © 2026 龙腾OS (ETQWFD).

---

## English

**Prompt Generator** is an open-source iOS / macOS app built entirely with SwiftUI. It connects to the Volcengine Ark API (Doubao models) to generate, translate, reverse-engineer, analyze and optimize AI prompts — with native Apple UI, zero third-party dependencies, and local-only data storage.

### Features

- **AI prompt generation** with SSE streaming (typewriter effect).
- **Chinese ↔ English translation** preserving terminology, weight syntax and formatting.
- **Reverse prompting** — describe the desired result, get a prompt that reproduces it.
- **Forward prediction** — inspect an existing prompt and preview likely output and risks.
- **Image to prompt** — PhotosPicker / camera, on-device Vision classification + OCR, then multimodal AI.
- **Prompt optimization** — enhance quality, detail, composition and lighting while preserving intent; automatically append a negative prompt to reduce deformed anatomy.
- **Prompt library** — 23 categories, 123 curated templates, 24 image-generation tips, searchable and one-tap fill.
- **History** — local JSON storage with search, favorites, swipe-to-delete, detail view and sharing.
- **Native sharing & copy**, light/dark/system appearance, Keychain-backed API key.
- **Auto update** via GitHub Releases API with SemVer comparison and native alerts.

### Requirements

- Xcode 15.0+ (15.4+ recommended)
- iOS 16.0+ / macOS 13.0+
- Swift 5.9
- A Volcengine Ark API key

### Build

```bash
git clone https://github.com/ETQWFD/prompt-generator.git
cd prompt-generator
open PromptGenerator.xcodeproj
```

Select your development team in **Signing & Capabilities**, choose an iPhone simulator or **My Mac**, then run.

Command line:

```bash
xcodebuild -project PromptGenerator.xcodeproj -scheme PromptGenerator \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

### Configure the API

1. Open the [Volcengine Ark console](https://console.volcengine.com/ark) and activate model service.
2. Create an API key.
3. In the app: **我的 → 设置 → 火山方舟 API**, paste the key, keep the default base URL `https://ark.cn-beijing.volces.com/api/v3/chat/completions`, choose a model or enter a custom endpoint ID, then tap **验证连接**.

The key is stored only in the local Keychain. Prompts and history never leave the device except when you explicitly send a request to the model endpoint you configured.

### Architecture

MVVM with SwiftUI. `Views → ViewModels → Services`. Networking is implemented with `URLSession` and `AsyncThrowingStream` for SSE, including timeout and retry handling. Vision runs on-device. History is persisted as JSON in Application Support. API keys live in Keychain. No third-party libraries.

### Update mechanism

The app calls `https://api.github.com/repos/ETQWFD/prompt-generator/releases/latest`, compares the release tag with the bundle version using SemVer, and presents a native alert linking to the release asset. Publish a new version with a `vX.Y.Z` tag and a GitHub Release.

### License

[MIT](LICENSE) © 2026 龙腾OS (ETQWFD).
