# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/lang/zh-CN/).

## [1.0.0] - 2026-12-13

### Added

- 首个正式版本，支持 iOS 16.0+ 与 macOS 13.0+，100% SwiftUI 原生界面。
- AI 提示语生成：接入火山方舟 Chat Completions API，支持 SSE 流式输出与打字机效果。
- 中英互译：保留专业术语、权重语法、换行与标点结构。
- 反推提示语：从目标结果反推出可复现的提示语、关键要素与负面提示词。
- 正向预判：分析提示语可能生成的画面、偏差风险与改进建议。
- 图片生成提示语：PhotosPicker / 相机拍摄，Vision 场景分类与 OCR，多模态 AI 生成提示语；AI 不可用时自动回退本地识别。
- 提示语优化：画质、细节、构图、光影、风格统一多方向优化；自动补充负面提示词；原文与优化文对比；一键复制与分享。
- 提示词百宝箱：23 个分类、123 个原创模板、24 条生图实战技巧，支持搜索、一键填入与复制。
- 历史记录：本地 JSON 持久化，支持搜索、收藏、侧滑删除、详情查看、分享与一键复制。
- 设置：API Key（Keychain）、Base URL、默认模型、自定义接入点、外观、清除历史/缓存、连接验证。
- 自动更新：GitHub Releases API + SemVer 比较，启动检查与手动检查，原生 Alert 引导下载。
- 深浅色自适应、iPhone / iPad / Mac 多尺寸适配。
- 网络错误统一映射、超时控制与指数退避重试。
- 隐私清单 `PrivacyInfo.xcprivacy`，无统计 SDK、无广告 SDK、无第三方 UI 库。
- GitHub Actions CI：iOS 模拟器与 macOS 双平台构建。

### Security

- API Key 仅存储于系统 Keychain，使用 `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`，不写入 UserDefaults，不参与 iCloud 同步。
- 历史记录仅保存在本机 Application Support，不上传服务器。
- 所有请求直连用户配置的 Base URL，不经过中转服务。

### Known Limitations

- 模板库为精选版本，未包含第三方站点的数万条提示词数据；可自行扩展 `PromptTemplates.swift`。
- 自动更新默认跳转 GitHub Release；上架 App Store 后需将下载地址替换为 App Store 链接。
- 图片理解质量取决于所选多模态模型与图片清晰度。
