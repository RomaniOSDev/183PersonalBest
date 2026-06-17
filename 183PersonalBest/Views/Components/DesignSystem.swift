import SwiftUI

// MARK: - Background

struct AppScreenBackground: View {
    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            AppGradients.screenGlow.ignoresSafeArea()
        }
    }
}

// MARK: - Cards

struct GlassCard<Content: View>: View {
    var accentBorder: Bool = false
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(16)
            .raisedCard(cornerRadius: 20, accentBorder: accentBorder)
    }
}

struct SectionHeaderView: View {
    let title: String
    var subtitle: String?
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(AppColors.text)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(AppColors.secondary)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.bold())
                    .foregroundStyle(AppColors.accent)
            }
        }
    }
}

// MARK: - Chips & Buttons

struct FilterChip: View {
    let title: String
    let icon: String?
    let isSelected: Bool
    let action: () -> Void

    init(_ title: String, icon: String? = nil, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isSelected = isSelected
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption.bold())
                }
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .foregroundStyle(isSelected ? .black : AppColors.text)
            .background {
                Capsule()
                    .fill(isSelected ? AnyShapeStyle(AppGradients.accentButton) : AnyShapeStyle(Color.white.opacity(0.08)))
            }
            .overlay {
                Capsule()
                    .stroke(
                        isSelected
                            ? AnyShapeStyle(Color.clear)
                            : AnyShapeStyle(AppGradients.edgeHighlight),
                        lineWidth: 1
                    )
            }
            .shadow(color: isSelected ? AppColors.accent.opacity(0.3) : .clear, radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

struct AccentButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .font(.subheadline)
            .foregroundStyle(.black)
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(AppGradients.accentButton, in: Capsule())
            .shadow(color: AppColors.accent.opacity(0.35), radius: 5, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}

struct TagChip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption2.weight(.medium))
            .foregroundStyle(AppColors.accent)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(AppColors.accent.opacity(0.16), in: Capsule())
            .overlay { Capsule().stroke(AppColors.accent.opacity(0.25), lineWidth: 0.5) }
    }
}

struct PRBadge: View {
    var body: some View {
        Text("PR")
            .font(.caption2.bold())
            .foregroundStyle(.black)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(AppGradients.accentButton, in: Capsule())
    }
}

// MARK: - Metrics

struct MetricTile: View {
    let icon: String
    let title: String
    let value: String
    var accent: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.body.bold())
                .foregroundStyle(accent ? AppColors.accent : AppColors.secondary)
                .frame(width: 34, height: 34)
                .background {
                    Circle()
                        .fill(accent ? AppColors.accent.opacity(0.18) : Color.white.opacity(0.08))
                }

            Text(value)
                .font(.title2.bold())
                .foregroundStyle(accent ? AppColors.accent : AppColors.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(title)
                .font(.caption)
                .foregroundStyle(AppColors.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .flatCard(cornerRadius: 16, accent: accent, accentFill: accent)
    }
}

struct StatRowView: View {
    let title: String
    let value: String
    var icon: String?

    var body: some View {
        HStack(spacing: 12) {
            if let icon {
                Image(systemName: icon)
                    .foregroundStyle(AppColors.accent)
                    .frame(width: 28, height: 28)
                    .background(AppColors.accent.opacity(0.12), in: Circle())
            }
            Text(title)
                .foregroundStyle(AppColors.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(AppColors.text)
        }
        .font(.subheadline)
    }
}

// MARK: - Progress

struct ProgressRingView: View {
    let progress: Double
    let lineWidth: CGFloat
    let size: CGFloat

    private var clamped: Double { min(max(progress, 0), 1) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(
                    AppGradients.accentButton,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            Text("\(Int(clamped * 100))%")
                .font(.caption.bold())
                .foregroundStyle(AppColors.text)
        }
        .frame(width: size, height: size)
    }
}

struct GoalProgressBar: View {
    let title: String
    let current: Double
    let target: Double
    let unit: String
    var deadline: String?

    private var progress: Double {
        guard target > 0 else { return 0 }
        return min(current / target, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.text)
                Spacer()
                Text("\(current.asRecordString()) / \(target.asRecordString()) \(unit)")
                    .font(.caption.bold())
                    .foregroundStyle(AppColors.accent)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.1))
                    Capsule()
                        .fill(AppGradients.accentBar)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 8)

            if let deadline {
                Text(deadline)
                    .font(.caption2)
                    .foregroundStyle(AppColors.secondary)
            }
        }
    }
}

// MARK: - Icon

struct ExerciseIconBadge: View {
    let iconName: String
    var size: CGFloat = 48

    var body: some View {
        Group {
            if iconName.isSingleEmoji {
                Text(iconName)
                    .font(.system(size: size * 0.45))
            } else {
                Image(systemName: iconName)
                    .font(.system(size: size * 0.38, weight: .semibold))
                    .foregroundStyle(AppColors.accent)
            }
        }
        .frame(width: size, height: size)
        .background { Circle().fill(AppGradients.iconBadge) }
        .overlay { Circle().stroke(AppColors.accent.opacity(0.35), lineWidth: 1) }
    }
}

// MARK: - Empty State

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 44))
                .foregroundStyle(AppColors.accent)
                .frame(width: 88, height: 88)
                .background {
                    Circle()
                        .fill(AppGradients.surfaceAccent)
                        .overlay { Circle().stroke(AppColors.accent.opacity(0.3), lineWidth: 1) }
                }

            Text(title)
                .font(.headline)
                .foregroundStyle(AppColors.text)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppColors.secondary)
                .multilineTextAlignment(.center)

            if let actionTitle, let action {
                AccentButton(actionTitle, icon: "plus", action: action)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .raisedCard(cornerRadius: 22)
    }
}

// MARK: - Form styling

struct FormSectionCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(AppColors.accent)
                .textCase(.uppercase)

            VStack(spacing: 12) {
                content
            }
            .padding(14)
            .flatCard(cornerRadius: 16)
        }
    }
}

struct SettingsRowCell: View {
    let icon: String
    let title: String
    var subtitle: String?
    var tint: Color = AppColors.accent
    var showChevron: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 38, height: 38)
                .background {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [tint.opacity(0.22), tint.opacity(0.08)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppColors.text)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(AppColors.secondary)
                }
            }

            Spacer()

            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppColors.secondary)
            }
        }
        .padding(14)
        .flatCard(cornerRadius: 16)
    }
}

struct IconPickerGrid: View {
    let icons: [String]
    @Binding var selected: String

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 10) {
            ForEach(icons, id: \.self) { icon in
                Button {
                    selected = icon
                    HapticService.lightImpact()
                } label: {
                    Group {
                        if icon.isSingleEmoji {
                            Text(icon).font(.title3)
                        } else {
                            Image(systemName: icon).font(.title3)
                        }
                    }
                    .frame(width: 44, height: 44)
                    .foregroundStyle(selected == icon ? .black : AppColors.text)
                    .background(
                        selected == icon ? AnyShapeStyle(AppGradients.accentButton) : AnyShapeStyle(Color.white.opacity(0.08)),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(
                                selected == icon
                                    ? AnyShapeStyle(Color.clear)
                                    : AnyShapeStyle(AppGradients.edgeHighlight),
                                lineWidth: 1
                            )
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}
