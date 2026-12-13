//
//  Components.swift
//  提示语生成器 (Prompt Generator)
//
//  原生 SwiftUI 通用组件：毛玻璃卡片、Toast、按钮、空状态等。
//  不依赖任何第三方 UI 库。
//

import SwiftUI

// MARK: - Toast

@MainActor
final class ToastCenter: ObservableObject {
    @Published var message: String = ""
    @Published var systemImage: String = "checkmark.circle.fill"
    @Published var isVisible: Bool = false

    private var dismissTask: Task<Void, Never>?

    func show(_ message: String, systemImage: String = "checkmark.circle.fill") {
        dismissTask?.cancel()
        self.message = message
        self.systemImage = systemImage
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            isVisible = true
        }
        dismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                self?.isVisible = false
            }
        }
    }
}

struct ToastView: View {
    let message: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Brand.accent)
            Text(message)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(3)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: Capsule())
        .overlay(
            Capsule().strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.12), radius: 16, x: 0, y: 6)
        .padding(.horizontal, 24)
        .accessibilityAddTraits(.isStaticText)
    }
}

// MARK: - 毛玻璃卡片

struct GlassCardModifier: ViewModifier {
    var padding: CGFloat
    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.07), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 12, x: 0, y: 6)
    }
}

extension View {
    func glassCard(padding: CGFloat = 18, cornerRadius: CGFloat = 22) -> some View {
        modifier(GlassCardModifier(padding: padding, cornerRadius: cornerRadius))
    }
}

// MARK: - 页面背景

struct AppBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Color.appBackground
            LinearGradient(
                colors: [
                    Brand.accent.opacity(colorScheme == .dark ? 0.20 : 0.10),
                    Color.clear,
                    Brand.accentSoft.opacity(colorScheme == .dark ? 0.14 : 0.06)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Brand.accent.opacity(colorScheme == .dark ? 0.16 : 0.09))
                .frame(width: 320, height: 320)
                .blur(radius: 90)
                .offset(x: 150, y: -260)
            Circle()
                .fill(Brand.accentSoft.opacity(colorScheme == .dark ? 0.12 : 0.07))
                .frame(width: 260, height: 260)
                .blur(radius: 100)
                .offset(x: -170, y: 330)
        }
        .ignoresSafeArea()
    }
}

// MARK: - 标题

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var systemImage: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .foregroundStyle(Brand.accent)
                }
                Text(title)
                    .font(.headline)
            }
            if let subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - 主按钮

struct PrimaryButton: View {
    let title: String
    var systemImage: String = "sparkles"
    var isLoading: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.white)
                } else {
                    Image(systemName: systemImage)
                }
                Text(isLoading ? "处理中…" : title)
                    .font(.body.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundStyle(.white)
            .background(Brand.gradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(isDisabled || isLoading ? 0.55 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled || isLoading)
    }
}

// MARK: - 选项胶囊

struct ChipView: View {
    let title: String
    var systemImage: String? = nil
    let isSelected: Bool
    var tint: Color = Brand.accent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.caption)
                }
                Text(title)
                    .font(.footnote.weight(.medium))
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .background(
                isSelected ? AnyShapeStyle(tint) : AnyShapeStyle(Material.thinMaterial),
                in: Capsule()
            )
            .overlay(
                Capsule().strokeBorder(
                    isSelected ? tint.opacity(0.0) : Color.primary.opacity(0.08),
                    lineWidth: 1
                )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 结果卡片

struct PromptResultCard: View {
    let title: String
    let content: String
    var negative: String? = nil
    var isStreaming: Bool = false
    var footerNote: String? = nil

    @EnvironmentObject private var toast: ToastCenter

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "text.quote")
                    .foregroundStyle(Brand.accent)
                Text(title)
                    .font(.headline)
                Spacer()
                if isStreaming {
                    ProgressView()
                        .controlSize(.small)
                }
            }

            if content.isEmpty {
                Text(isStreaming ? "正在生成…" : "暂无内容")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 6)
            } else {
                Text(content)
                    .font(.body)
                    .lineSpacing(4)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if let negative, !negative.isEmpty {
                Divider()
                VStack(alignment: .leading, spacing: 6) {
                    Label("负面提示词", systemImage: "exclamationmark.shield")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.orange)
                    Text(negative)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if let footerNote, !footerNote.isEmpty {
                Text(footerNote)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            if !content.isEmpty {
                HStack(spacing: 18) {
                    Button {
                        Platform.copy(content)
                        toast.show("提示语已复制")
                    } label: {
                        Label("复制", systemImage: "doc.on.doc")
                    }
                    ShareLink(item: content, subject: Text(title), message: Text("来自「提示语生成器」")) {
                        Label("分享", systemImage: "square.and.arrow.up")
                    }
                    Spacer()
                    Text("\(content.count) 字符")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .font(.footnote.weight(.medium))
                .foregroundStyle(Brand.accent)
            }
        }
        .glassCard()
    }
}

// MARK: - 空状态

struct EmptyStateView: View {
    let title: String
    let message: String
    var systemImage: String = "tray"

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .padding(.horizontal, 24)
    }
}

// MARK: - 提示横幅

struct NoticeBanner: View {
    let message: String
    var systemImage: String = "info.circle.fill"

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: systemImage)
                .foregroundStyle(Brand.accent)
            Text(message)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

// MARK: - 信息行

struct InfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}
