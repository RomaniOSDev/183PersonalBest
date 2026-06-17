import SwiftUI

// MARK: - Gradients (static, reused — no per-frame allocation)

enum AppGradients {
    static let surface = LinearGradient(
        colors: [Color.white.opacity(0.12), Color.white.opacity(0.04)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let surfaceAccent = LinearGradient(
        colors: [AppColors.accent.opacity(0.14), Color.white.opacity(0.04)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentButton = LinearGradient(
        colors: [AppColors.accent, AppColors.accent.opacity(0.82)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentBar = LinearGradient(
        colors: [AppColors.accent.opacity(0.65), AppColors.accent],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let iconBadge = LinearGradient(
        colors: [AppColors.accent.opacity(0.32), Color.white.opacity(0.06)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let screenGlow = LinearGradient(
        colors: [AppColors.accent.opacity(0.14), .clear, AppColors.background.opacity(0.5)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let heroFade = LinearGradient(
        colors: [.clear, AppColors.background.opacity(0.45), AppColors.background.opacity(0.94)],
        startPoint: .top,
        endPoint: .bottom
    )

    static let imageWidgetFade = LinearGradient(
        colors: [.clear, AppColors.background.opacity(0.88)],
        startPoint: .center,
        endPoint: .bottom
    )

    static let edgeHighlight = LinearGradient(
        colors: [Color.white.opacity(0.22), Color.white.opacity(0.05)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Depth modifiers
// Performance rules:
// • flatCard  → scroll list cells (gradient + border, zero shadows)
// • raisedCard → section cards, max ~6 per screen (one light shadow)
// • heroCard  → single hero per screen (one shadow, slightly stronger)

private struct FlatCardModifier: ViewModifier {
    var cornerRadius: CGFloat
    var accent: Bool
    var accentFill: Bool

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(accentFill ? AppGradients.surfaceAccent : AppGradients.surface)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(
                                accent
                                    ? AnyShapeStyle(AppColors.accent.opacity(0.38))
                                    : AnyShapeStyle(AppGradients.edgeHighlight),
                                lineWidth: accent ? 1.5 : 1
                            )
                    }
            }
    }
}

private struct RaisedCardModifier: ViewModifier {
    var cornerRadius: CGFloat
    var accentBorder: Bool

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppGradients.surface)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(
                                accentBorder
                                    ? AnyShapeStyle(AppColors.accent.opacity(0.35))
                                    : AnyShapeStyle(AppGradients.edgeHighlight),
                                lineWidth: 1
                            )
                    }
            }
            .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
    }
}

private struct HeroCardModifier: ViewModifier {
    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppGradients.edgeHighlight, lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

extension View {
    /// Lightweight depth for scrolling cells — no shadow.
    func flatCard(cornerRadius: CGFloat = 18, accent: Bool = false, accentFill: Bool = false) -> some View {
        modifier(FlatCardModifier(cornerRadius: cornerRadius, accent: accent, accentFill: accentFill))
    }

    /// Section-level depth — single shadow, use sparingly.
    func raisedCard(cornerRadius: CGFloat = 20, accentBorder: Bool = false) -> some View {
        modifier(RaisedCardModifier(cornerRadius: cornerRadius, accentBorder: accentBorder))
    }

    /// Hero banners only — max one per visible screen.
    func heroCard(cornerRadius: CGFloat = 24) -> some View {
        modifier(HeroCardModifier(cornerRadius: cornerRadius))
    }
}
