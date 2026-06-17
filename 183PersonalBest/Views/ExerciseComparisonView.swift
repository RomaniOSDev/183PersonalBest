import SwiftUI
import Charts

struct ExerciseComparisonView: View {
    @EnvironmentObject private var store: ExerciseStore

    @State private var firstID: UUID?
    @State private var secondID: UUID?

    private var activeExercises: [Exercise] {
        store.activeExercises.filter { $0.records.isEmpty == false }
    }

    var body: some View {
        ZStack {
            AppScreenBackground()

            ScrollView {
                VStack(spacing: 18) {
                    pickerSection

                    if let firstID, let secondID,
                       let first = store.exercise(id: firstID),
                       let second = store.exercise(id: secondID) {
                        comparisonChart(first: first, second: second)
                        exerciseSummary(first: first, second: second)
                        categoryTable
                    } else {
                        EmptyStateView(
                            icon: "chart.xyaxis.line",
                            title: "Select exercises",
                            message: "Choose two exercises with records to compare their progress."
                        )
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Compare")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if firstID == nil { firstID = activeExercises.first?.id }
            if secondID == nil { secondID = activeExercises.dropFirst().first?.id }
        }
    }

    private var pickerSection: some View {
        GlassCard {
            VStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Exercise A")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.accent)
                    Picker("Exercise 1", selection: $firstID) {
                        Text("Select").tag(Optional<UUID>.none)
                        ForEach(activeExercises) { exercise in
                            Text(exercise.name).tag(Optional(exercise.id))
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Exercise B")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.secondary)
                    Picker("Exercise 2", selection: $secondID) {
                        Text("Select").tag(Optional<UUID>.none)
                        ForEach(activeExercises) { exercise in
                            Text(exercise.name).tag(Optional(exercise.id))
                        }
                    }
                }
            }
        }
    }

    private func exerciseSummary(first: Exercise, second: Exercise) -> some View {
        HStack(spacing: 12) {
            summaryTile(exercise: first, color: AppColors.accent)
            summaryTile(exercise: second, color: .white.opacity(0.7))
        }
    }

    private func summaryTile(exercise: Exercise, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(exercise.name)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)
                .lineLimit(1)
            Text(exercise.currentRecordValue.asRecordString())
                .font(.title2.bold())
                .foregroundStyle(AppColors.text)
            Text("\(exercise.records.count) records")
                .font(.caption2)
                .foregroundStyle(AppColors.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(color.opacity(0.3), lineWidth: 1)
        }
    }

    private func comparisonChart(first: Exercise, second: Exercise) -> some View {
        GlassCard {
            SectionHeaderView(title: "Progress Comparison", subtitle: "Relative improvement from baseline (%)")

            let firstSeries = AnalyticsService.normalizedProgressSeries(for: first)
            let secondSeries = AnalyticsService.normalizedProgressSeries(for: second)

            Chart {
                ForEach(firstSeries, id: \.date) { point in
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Progress", point.percent),
                        series: .value("Exercise", first.name)
                    )
                    .foregroundStyle(AppColors.accent)
                    .lineStyle(StrokeStyle(lineWidth: 2.5))
                }
                ForEach(secondSeries, id: \.date) { point in
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Progress", point.percent),
                        series: .value("Exercise", second.name)
                    )
                    .foregroundStyle(.white.opacity(0.7))
                    .lineStyle(StrokeStyle(lineWidth: 2.5))
                }
            }
            .frame(height: 220)
            .padding(.top, 8)

            HStack(spacing: 16) {
                HStack(spacing: 6) {
                    Circle().fill(AppColors.accent).frame(width: 8, height: 8)
                    Text(first.name).font(.caption).foregroundStyle(AppColors.text).lineLimit(1)
                }
                HStack(spacing: 6) {
                    Circle().fill(.white.opacity(0.7)).frame(width: 8, height: 8)
                    Text(second.name).font(.caption).foregroundStyle(AppColors.text).lineLimit(1)
                }
            }
        }
    }

    private var categoryTable: some View {
        GlassCard {
            SectionHeaderView(title: "Category Progress")

            ForEach(AnalyticsService.categoryProgressTable(from: store.activeExercises), id: \.category) { row in
                CategoryProgressCell(category: row.category, exercises: row.exercises, records: row.records)
                if row.category != Category.allCases.last {
                    Divider().overlay(.white.opacity(0.08))
                }
            }
        }
    }
}
