//
//  Platform.swift
//  提示语生成器 (Prompt Generator)
//
//  跨平台（iOS / macOS）基础适配层。所有平台差异集中在这里，
//  业务代码只使用统一 API，避免条件编译散落在视图中。
//

import SwiftUI

#if os(iOS)
import UIKit
typealias PlatformImage = UIImage
#else
import AppKit
typealias PlatformImage = NSImage
#endif

// MARK: - 平台能力

enum Platform {
    static func copy(_ text: String) {
        guard !text.isEmpty else { return }
        #if os(iOS)
        UIPasteboard.general.string = text
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #else
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
    }

    static func open(_ url: URL) {
        #if os(iOS)
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
        #else
        NSWorkspace.shared.open(url)
        #endif
    }

    static func successFeedback() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }

    static func warningFeedback() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        #endif
    }
}

// MARK: - 颜色

extension Color {
    static var appBackground: Color {
        #if os(iOS)
        Color(uiColor: .systemBackground)
        #else
        Color(nsColor: .windowBackgroundColor)
        #endif
    }

    static var appSecondaryBackground: Color {
        #if os(iOS)
        Color(uiColor: .secondarySystemBackground)
        #else
        Color(nsColor: .underPageBackgroundColor)
        #endif
    }

    static var appGroupedBackground: Color {
        #if os(iOS)
        Color(uiColor: .systemGroupedBackground)
        #else
        Color(nsColor: .windowBackgroundColor)
        #endif
    }
}

enum Brand {
    static let accent = Color(red: 0.36, green: 0.36, blue: 0.92)
    static let accentSoft = Color(red: 0.52, green: 0.40, blue: 0.95)
    static let gradient = LinearGradient(
        colors: [accent, accentSoft],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let warmGradient = LinearGradient(
        colors: [Color(red: 0.96, green: 0.45, blue: 0.42), Color(red: 0.93, green: 0.36, blue: 0.62)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - 图片桥接

extension Image {
    init(platformImage: PlatformImage) {
        #if os(iOS)
        self.init(uiImage: platformImage)
        #else
        self.init(nsImage: platformImage)
        #endif
    }
}

#if os(iOS)
extension UIImage {
    /// 压缩到指定最长边并编码为 JPEG Base64，供多模态接口使用。
    func jpegBase64(maxDimension: CGFloat = 1280, quality: CGFloat = 0.72) -> String? {
        let resized = self.resized(maxDimension: maxDimension)
        return resized.jpegData(compressionQuality: quality)?.base64EncodedString()
    }

    func resized(maxDimension: CGFloat) -> UIImage {
        let size = self.size
        guard size.width > 0, size.height > 0 else { return self }
        let longest = max(size.width, size.height)
        guard longest > maxDimension else { return self }
        let scale = maxDimension / longest
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: target)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: target))
        }
    }

    var cgImageValue: CGImage? { cgImage }
}
#else
extension NSImage {
    func jpegBase64(maxDimension: CGFloat = 1280, quality: CGFloat = 0.72) -> String? {
        let resized = self.resized(maxDimension: maxDimension)
        guard let tiff = resized.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff)
        else { return nil }
        let data = bitmap.representation(
            using: .jpeg,
            properties: [.compressionFactor: quality]
        )
        return data?.base64EncodedString()
    }

    func resized(maxDimension: CGFloat) -> NSImage {
        let size = self.size
        guard size.width > 0, size.height > 0 else { return self }
        let longest = max(size.width, size.height)
        guard longest > maxDimension else { return self }
        let scale = maxDimension / longest
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let image = NSImage(size: target)
        image.lockFocus()
        self.draw(
            in: CGRect(origin: .zero, size: target),
            from: CGRect(origin: .zero, size: size),
            operation: .copy,
            fraction: 1
        )
        image.unlockFocus()
        return image
    }

    var cgImageValue: CGImage? {
        var rect = CGRect(origin: .zero, size: size)
        return cgImage(forProposedRect: &rect, context: nil, hints: nil)
    }
}
#endif

// MARK: - 视图适配

extension View {
    /// iOS 使用 inline 导航标题；macOS 该 API 不存在，直接透传。
    @ViewBuilder
    func compactNavigationTitle() -> some View {
        #if os(iOS)
        self.navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }

    func hideScrollBackground() -> some View {
        #if os(iOS)
        self.scrollContentBackground(.hidden)
        #else
        self
        #endif
    }

    @ViewBuilder
    func disableAutoCapitalization() -> some View {
        #if os(iOS)
        self
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled(true)
        #else
        self.autocorrectionDisabled(true)
        #endif
    }
}
