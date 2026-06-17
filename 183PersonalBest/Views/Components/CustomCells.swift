import SwiftUI

// MARK: - Exercise Card (flat — scroll-optimized)

struct ExerciseCardCell: View {
    let exercise: Exercise
    let onFavoriteTap: () -> Void

    private var progressToGoal: Double? {
        guard let goal = exercise.goal, goal > 0 else { return nil }
        return min(exercise.currentRecordValue / goal, 1)
    }

    var body: some View {
        HStack(spacing: 14) {
            ExerciseIconBadge(iconName: exercise.iconName, size: 52)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Text(exercise.name)
                        .font(.headline)
                        .foregroundStyle(AppColors.text)
                        .lineLimit(1)

                    if exercise.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundStyle(AppColors.accent)
                    }
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(exercise.currentRecordValue.asRecordString())
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(AppColors.accent)
                    Text(exercise.unit)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppColors.accent.opacity(0.8))
                }

                HStack(spacing: 12) {
                    Label(Formatters.shortDate.string(from: exercise.currentRecordDate), systemImage: "calendar")
                    Label("\(exercise.records.count)", systemImage: "list.bullet")
                }
                .font(.caption)
                .foregroundStyle(AppColors.secondary)
                .labelStyle(.titleAndIcon)

                if let progress = progressToGoal {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.08))
                            Capsule()
                                .fill(AppGradients.accentBar)
                                .frame(width: geo.size.width * progress)
                        }
                    }
                    .frame(height: 4)
                }
            }

            VStack(spacing: 14) {
                Button(action: onFavoriteTap) {
                    Image(systemName: exercise.isFavorite ? "heart.fill" : "heart")
                        .font(.body)
                        .foregroundStyle(exercise.isFavorite ? AppColors.accent : AppColors.secondary)
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.07), in: Circle())
                }
                .buttonStyle(.plain)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppColors.secondary.opacity(0.6))
            }
        }
        .padding(16)
        .flatCard(cornerRadius: 20, accent: exercise.isPinned)
        .opacity(exercise.isArchived ? 0.65 : 1)
    }
}

// MARK: - Record Card (flat)

struct RecordCardCell: View {
    let record: Record
    let unit: String
    let isPR: Bool

    var body: some View {
        HStack(spacing: 14) {
            VStack(spacing: 2) {
                Text(record.date.formatted(.dateTime.day()))
                    .font(.title3.bold())
                    .foregroundStyle(AppColors.text)
                Text(record.date.formatted(.dateTime.month(.abbreviated)))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AppColors.secondary)
            }
            .frame(width: 44)

            RoundedRectangle(cornerRadius: 1)
                .fill(AppGradients.accentBar)
                .frame(width: 3)
                .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text("\(record.value.asRecordString()) \(unit)")
                        .font(.headline)
                        .foregroundStyle(AppColors.accent)
                    if isPR { PRBadge() }
                }

                if let note = record.note, note.isEmpty == false {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(AppColors.text)
                        .lineLimit(2)
                }

                if record.tags.isEmpty == false {
                    HStack(spacing: 6) {
                        ForEach(record.tags, id: \.self) { tag in
                            TagChip(text: tag)
                        }
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .flatCard(cornerRadius: 16, accent: isPR, accentFill: isPR)
    }
}

// MARK: - Achievement Cell

struct AchievementCell: View {
    let achievement: Achievement

    var body: some View {
        HStack(spacing: 14) {
            Text(achievement.emoji)
                .font(.title2)
                .frame(width: 46, height: 46)
                .background {
                    Circle()
                        .fill(achievement.isUnlocked ? AppGradients.surfaceAccent : AppGradients.surface)
                        .overlay {
                            Circle().stroke(
                                achievement.isUnlocked
                                    ? AppColors.accent.opacity(0.35)
                                    : Color.white.opacity(0.08),
                                lineWidth: 1
                            )
                        }
                }
                .grayscale(achievement.isUnlocked ? 0 : 0.85)

            VStack(alignment: .leading, spacing: 2) {
                Text(achievement.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(achievement.isUnlocked ? AppColors.text : AppColors.secondary)
                Text(achievement.isUnlocked ? "Unlocked" : "Locked")
                    .font(.caption2)
                    .foregroundStyle(achievement.isUnlocked ? AppColors.accent : AppColors.secondary.opacity(0.7))
            }

            Spacer()

            Image(systemName: achievement.isUnlocked ? "checkmark.seal.fill" : "lock.fill")
                .foregroundStyle(achievement.isUnlocked ? AppColors.accent : AppColors.secondary.opacity(0.5))
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Recent Record Cell

struct RecentRecordCell: View {
    let item: GlobalRecordItem

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.exerciseName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.text)
                Text(Formatters.shortDate.string(from: item.date))
                    .font(.caption)
                    .foregroundStyle(AppColors.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(item.value.asRecordString())
                    .font(.title3.bold())
                    .foregroundStyle(AppColors.accent)
                Text(item.unit)
                    .font(.caption2)
                    .foregroundStyle(AppColors.secondary)
            }
        }
        .padding(.vertical, 10)
    }
}

// MARK: - Template Cell (flat)

struct TemplateCell: View {
    let template: ExerciseTemplate
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 14) {
            ExerciseIconBadge(iconName: template.iconName, size: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text(template.name)
                    .font(.headline)
                    .foregroundStyle(AppColors.text)
                HStack(spacing: 8) {
                    Text(template.category.title)
                    Text("•")
                    Text(template.unit)
                    if let goal = template.goal {
                        Text("•")
                        Text("Goal \(goal.asRecordString())")
                    }
                }
                .font(.caption)
                .foregroundStyle(AppColors.secondary)
            }

            Spacer()

            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(isSelected ? AppColors.accent : AppColors.secondary.opacity(0.5))
        }
        .padding(14)
        .flatCard(cornerRadius: 16, accent: isSelected, accentFill: isSelected)
    }
}

// MARK: - Category Progress Cell

struct CategoryProgressCell: View {
    let category: Category
    let exercises: Int
    let records: Int

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: categoryIcon)
                .foregroundStyle(AppColors.accent)
                .frame(width: 34, height: 34)
                .background {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(AppGradients.surfaceAccent)
                }

            Text(category.title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppColors.text)

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(records) records")
                    .font(.caption.bold())
                    .foregroundStyle(AppColors.accent)
                Text("\(exercises) exercises")
                    .font(.caption2)
                    .foregroundStyle(AppColors.secondary)
            }
        }
        .padding(.vertical, 8)
    }

    private var categoryIcon: String {
        switch category {
        case .strength: return "dumbbell.fill"
        case .cardio: return "heart.fill"
        case .flexibility: return "figure.cooldown"
        case .running: return "figure.run"
        case .cycling: return "bicycle"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

// MARK: - Navigation Row (raised — single item per tap target)

struct NavigationRowCell: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(AppColors.accent)
                .frame(width: 46, height: 46)
                .background {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(AppGradients.surfaceAccent)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppColors.text)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(AppColors.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppColors.secondary)
        }
        .padding(16)
        .raisedCard(cornerRadius: 18)
    }
}
