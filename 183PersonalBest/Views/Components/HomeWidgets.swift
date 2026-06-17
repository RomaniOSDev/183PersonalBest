import SwiftUI

// MARK: - Hero Banner (hero depth — one per screen)

struct HomeHeroBanner: View {
    let greeting: String
    let subtitle: String
    let streak: Int

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image("HomeHero")
                .resizable()
                .scaledToFill()
                .frame(height: 200)
                .clipped()

            AppGradients.heroFade

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(greeting)
                        .font(.title.bold())
                        .foregroundStyle(AppColors.text)
                        .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(AppColors.secondary)
                        .lineLimit(2)
                }

                Spacer()

                VStack(spacing: 4) {
                    Image("WidgetStreak")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 54, height: 54)
                        .clipShape(Circle())
                        .overlay { Circle().stroke(AppGradients.accentButton, lineWidth: 2) }
                        .shadow(color: AppColors.accent.opacity(0.35), radius: 4, x: 0, y: 2)

                    Text("\(streak)d")
                        .font(.caption.bold())
                        .foregroundStyle(AppColors.accent)
                }
            }
            .padding(16)
        }
        .frame(height: 200)
        .heroCard(cornerRadius: 24)
    }
}

// MARK: - Image Widget (flat — 4 in grid, no shadow)

struct HomeImageWidget: View {
    let imageName: String
    let title: String
    let value: String
    let subtitle: String
    var action: (() -> Void)?

    var body: some View {
        Button {
            action?()
            HapticService.lightImpact()
        } label: {
            ZStack(alignment: .bottomLeading) {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(minHeight: 140)
                    .clipped()

                AppGradients.imageWidgetFade

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.accent)
                    Text(value)
                        .font(.title2.bold())
                        .foregroundStyle(AppColors.text)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(AppColors.secondary)
                }
                .padding(12)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 140)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppGradients.edgeHighlight, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Quick Action

struct HomeQuickAction: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title3.bold())
                    .foregroundStyle(color)
                    .frame(width: 54, height: 54)
                    .background {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [color.opacity(0.22), color.opacity(0.08)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(color.opacity(0.25), lineWidth: 1)
                            }
                    }

                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppColors.text)
                    .lineLimit(1)
            }
            .frame(width: 80)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Mini Week Chart

struct HomeWeekActivityBar: View {
    let days: [HomeViewModel.WeekDayActivity]

    private var maxCount: Int {
        max(days.map(\.count).max() ?? 1, 1)
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(days) { day in
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(barStyle(for: day))
                        .frame(height: max(8, CGFloat(day.count) / CGFloat(maxCount) * 56))

                    Text(day.label)
                        .font(.system(size: 10, weight: day.isToday ? .bold : .medium))
                        .foregroundStyle(day.isToday ? AppColors.accent : AppColors.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 80)
    }

    private func barStyle(for day: HomeViewModel.WeekDayActivity) -> LinearGradient {
        if day.isToday {
            return AppGradients.accentButton
        }
        if day.count > 0 {
            return LinearGradient(
                colors: [AppColors.accent.opacity(0.45), AppColors.accent.opacity(0.7)],
                startPoint: .bottom,
                endPoint: .top
            )
        }
        return LinearGradient(
            colors: [Color.white.opacity(0.06), Color.white.opacity(0.1)],
            startPoint: .bottom,
            endPoint: .top
        )
    }
}

// MARK: - Favorite Mini Card (flat — horizontal scroll)

struct HomeFavoriteCard: View {
    let exercise: Exercise

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ExerciseIconBadge(iconName: exercise.iconName, size: 40)

            Text(exercise.name)
                .font(.subheadline.bold())
                .foregroundStyle(AppColors.text)
                .lineLimit(1)

            Text("\(exercise.currentRecordValue.asRecordString()) \(exercise.unit)")
                .font(.headline)
                .foregroundStyle(AppColors.accent)
        }
        .padding(14)
        .frame(width: 140, alignment: .leading)
        .flatCard(cornerRadius: 16, accent: true, accentFill: true)
    }
}

// MARK: - PR Highlight (raised — featured block)

struct HomePRHighlight: View {
    let item: GlobalRecordItem

    var body: some View {
        HStack(spacing: 14) {
            Image("WidgetStreak")
                .resizable()
                .scaledToFill()
                .frame(width: 58, height: 58)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(AppColors.accent.opacity(0.4), lineWidth: 1)
                }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text("Latest PR")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppColors.accent)
                    PRBadge()
                }
                Text(item.exerciseName)
                    .font(.headline)
                    .foregroundStyle(AppColors.text)
                Text("\(item.value.asRecordString()) \(item.unit) • \(Formatters.shortDate.string(from: item.date))")
                    .font(.caption)
                    .foregroundStyle(AppColors.secondary)
            }

            Spacer()
        }
        .padding(14)
        .raisedCard(cornerRadius: 18, accentBorder: true)
    }
}
