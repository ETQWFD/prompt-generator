# 架构设计 · Architecture

## 目标

- 完全原生：SwiftUI + Apple Framework，零第三方依赖。
- 可维护：MVVM 分层，业务逻辑不散落在 View。
- 可降级：AI 不可用时，生成与优化仍有本地兜底结果。
- 可上架：异步错误处理、隐私清单、深浅色适配、iPhone / iPad / Mac 布局。

## 分层

```
View (SwiftUI)
  │ 绑定 @StateObject / @EnvironmentObject
  ▼
ViewModel (@MainActor ObservableObject)
  │ 组织请求、维护状态、保存历史
  ▼
Service
  ├─ DoubaoService     流式 / 非流式 / 多模态 / 重试
  ├─ PromptEngine      系统提示词 / 解析 / 离线兜底
  ├─ VisionAnalyzer    Vision 分类与 OCR
  ├─ KeychainStore     API Key
  ├─ SettingsStore     设置持久化
  ├─ HistoryStore      历史 JSON
  └─ UpdateChecker     GitHub Releases + SemVer
```

界面层只依赖 ViewModel 的 `@Published` 状态；网络与存储错误统一转换为中文字符串，由 View 以原生 Alert / 内联 Notice 呈现。

## 关键数据流

### 1. 生成提示语

1. View 读取输入与模式，调用 `GenerateViewModel.generate(settings:history:)`。
2. 无 Key：使用 `PromptEngine.localGeneration` 直接产出离线结果。
3. 有 Key：`DoubaoService.streamChat` 返回 `AsyncThrowingStream<String, Error>`。
4. ViewModel 在 `@MainActor` 上逐段拼接，驱动打字机效果。
5. 完成后清理输出、写入 `HistoryStore`，并记录 `lastSavedID` 防止重复保存。

### 2. 图片生成提示语

1. `PhotosPicker` / `UIImagePickerController` 选择图片。
2. `VisionAnalyzer` 在 `Task.detached` 中执行 `VNClassifyImageRequest` 与 `VNRecognizeTextRequest`。
3. 图片压缩为 JPEG Base64，与 Vision 上下文一起发送给多模态模型。
4. `PromptEngine.parseImageResult` 解析「画面描述 / 生成提示语 / 负面提示词」。
5. 请求失败时自动回退到本地标签拼接，保证仍有可用结果。

### 3. 提示语优化

1. `PromptEngine.optimizationSystem` 生成严格三段式系统提示词。
2. 模型返回固定标记：`【优化后提示语】`、`【负面提示词】`、`【优化说明】`。
3. `parseOptimization` 按标记切片；若模型未遵守格式，则整段作为优化结果并使用默认负面词。
4. View 使用 `PromptResultCard` 并排对比原文与优化文，支持分别复制/分享。

### 4. 历史记录

`HistoryStore` 在 Application Support/PromptGenerator/history.json 中读写：

```json
[
  {
    "id": "UUID",
    "title": "雨夜东京街头",
    "content": "雨夜的东京街头……",
    "negativePrompt": "lowres, bad anatomy, ...",
    "sourceText": "用户原始输入",
    "category": "generation",
    "createdAt": "2026-12-13T12:00:00Z",
    "isFavorite": false,
    "note": null
  }
]
```

- 原子写入，避免半写文件。
- 解码失败时把原文件备份为 `history.corrupt.json`，避免直接丢失。
- 最多 1,200 条；超出时优先删除最旧的非收藏记录。

### 5. 自动更新

`UpdateChecker` 请求 GitHub `releases/latest`，将 `tag_name` 与 `CFBundleShortVersionString` 做 SemVer 比较：

- 逐段比较数字；
- 核心版本相同，正式版优先于预发布版；
- 发现新版本时通过 `@Published availableRelease` 触发根视图原生 Alert；
- 自动检查 24 小时内不重复请求，失败静默；手动检查显示明确结果。

## 并发与线程

- 所有 ViewModel、Settings、History、Toast、UpdateChecker 均标记 `@MainActor`。
- 网络使用 `async/await`，UI 更新始终回到主线程。
- Vision 在后台 `Task.detached` 执行，避免阻塞主线程。
- 流式请求在消费端取消时通过 `continuation.onTermination` 取消底层 Task。
- 关键状态（`isStreaming`、`isWorking`）在成功、失败、取消路径均会复位。

## 错误策略

| 层 | 策略 |
| --- | --- |
| URLSession | 超时、断网、DNS、连接中断统一映射为中文 `DoubaoError` |
| HTTP | 401/403/404/429/5xx 分别给出可执行提示 |
| SSE | 中途 `error` 字段立即抛出；已输出内容不重试 |
| 业务 | 无 Key 时生成/优化走离线兜底；翻译与推理提示配置 Key |
| UI | 原生 Alert 呈现失败；复制等轻操作使用 Toast |

## UI 规范

- `NavigationStack` + `TabView`；页面切换使用系统转场。
- 卡片：`ultraThinMaterial` + 1px 描边 + 轻阴影。
- 弹窗：`alert`、`confirmationDialog`；加载：`ProgressView`；分享：`ShareLink`。
- 颜色：`Brand.accent` / 渐变；背景自动适配深浅色。
- 字体：系统动态字体；不写死像素字号。
- 适配：内容最大宽度约束 + 自适应网格；iPhone 单列、iPad 双列对比。

## 扩展点

- **新增模板**：`PromptTemplates.swift` 增加 `TemplateCategory` 或 `template(...)`。
- **新增模型供应商**：实现一个与 `DoubaoService` 同协议的 Service，或在 `DoubaoService` 中兼容 OpenAI 格式。
- **新增更新渠道**：替换 `UpdateChecker.releasesAPI` 或在 `preferredURL` 中返回 App Store 链接。
- **云同步**：为 `HistoryStore` 增加 CloudKit 适配层，保持本地 JSON 为缓存。

## 质量检查清单

- [x] 无强制解包
- [x] 无第三方 UI 库
- [x] API Key 使用 Keychain
- [x] 网络请求具备超时与重试
- [x] 取消路径复位状态
- [x] 深色 / 浅色模式
- [x] iPhone / iPad / Mac 布局
- [x] 隐私清单
- [x] iOS / macOS CI 构建
