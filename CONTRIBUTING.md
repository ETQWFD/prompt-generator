# 贡献指南 · Contributing

感谢你愿意为「提示语生成器」贡献代码、模板或文档。

## 行为准则

- 尊重所有贡献者，讨论对事不对人。
- 不提交任何侵犯版权、隐私或违反当地法律的内容。
- 不提交真实 API Key、证书、签名文件或用户数据。

## 开发环境

1. 安装 Xcode 15.0+（推荐 15.4+）。
2. Fork 并克隆仓库：

```bash
git clone https://github.com/<your-name>/prompt-generator.git
cd prompt-generator
open PromptGenerator.xcodeproj
```

3. 在 **Signing & Capabilities** 选择个人开发团队。
4. 运行 iOS 16+ 模拟器或 macOS 13+。

## 分支与提交

- 从 `main` 创建分支：`feat/xxx`、`fix/xxx`、`docs/xxx`。
- 提交信息遵循 Conventional Commits：
  - `feat: 新增模板导入`
  - `fix: 修复流式输出中断后的状态`
  - `docs: 补充 API 配置说明`
  - `refactor: 拆分历史存储`
- 一个 PR 只做一件事，避免混合无关改动。

## 代码规范

- 使用 SwiftUI 原生组件，不引入第三方 UI 库。
- 新增逻辑遵循 MVVM：View 不直接发网络请求，ViewModel 不直接操作 UIKit/AppKit 控件。
- 网络请求必须处理错误、取消与超时；不要使用强制解包。
- 面向用户的文案使用简体中文；代码注释可使用中文。
- 新增颜色、圆角、间距优先复用 `Brand` 与 `Components.swift` 中的定义。
- 保持 iOS 16 / macOS 13 可编译，避免使用更高版本才有的 API；如必须使用，需 `@available` 降级。
- 所有弹窗使用原生 `alert` / `confirmationDialog`，Toast 使用项目内置组件。

## 新增模板

模板集中在 `PromptGenerator/Data/PromptTemplates.swift`：

```swift
template("模板标题", "完整提示词正文", tags: ["标签"])
```

- 提示词需为原创或明确授权内容。
- 描述具体、可执行，避免空泛形容词堆叠。
- 涉及人物时，主动写清正常人体结构、自然五官与完整手指。
- 新增分类需同步更新 README 中的数量说明。

## 提交前检查

```bash
xcodebuild -project PromptGenerator.xcodeproj \
  -scheme PromptGenerator \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build

xcodebuild -project PromptGenerator.xcodeproj \
  -scheme PromptGenerator \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO build
```

- [ ] iOS 与 macOS 均构建通过
- [ ] 无新增编译警告（尽量）
- [ ] 已在浅色与深色模式检查布局
- [ ] 已在 iPhone 与 iPad 尺寸检查布局
- [ ] 未提交密钥、证书或个人数据
- [ ] 已更新 CHANGELOG（如为用户可见改动）

## 报告问题

请使用 GitHub Issue 模板，并提供：

- 设备型号与系统版本
- Xcode 版本
- 复现步骤
- 期望结果与实际结果
- 相关日志或截图（请先移除 API Key 等敏感信息）

## 许可证

提交贡献即表示你同意将贡献内容以 [MIT License](LICENSE) 授权给本项目。
