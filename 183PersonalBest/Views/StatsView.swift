import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject private var store: ExerciseStore
    @StateObject private var viewModel = StatsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppScreenBackground()

                ScrollView {
                    VStack(spacing: 18) {
                        streaksSection
                        overviewSection
                        heatmapSection
                        activityChart
                        comparisonLink
                        recentRecordsSection
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Global Stats")
        }
    }

    private var streaksSection: some View {
        let streaks = viewModel.streakInfo(from: store.exercises)
        return HStack(spacing: 12) {
            MetricTile(icon: "flame.fill", title: "Day streak", value: "\(streaks.currentDayStreak)", accent: true)
            MetricTile(icon: "calendar", title: "Week streak", value: "\(streaks.currentWeekStreak)")
            MetricTile(icon: "trophy.fill", title: "Best streak", value: "\(streaks.longestDayStreak)")
        }
    }

    private var overviewSection: some View {
        GlassCard {
            SectionHeaderView(title: "Overview", subtitle: "Your training summary")

            VStack(spacing: 12) {
                StatRowView(title: "Active exercises", value: "\(store.activeExercises.count)", icon: "figure.strengthtraining.traditional")

                if let popular = viewModel.mostPopularExercise(from: store.exercises) {
                    StatRowView(title: "Most popular", value: popular.name, icon: "star.fill")
                    StatRowView(title: "Its records", value: "\(popular.records.count)", icon: "list.bullet")
                }

                if let biggest = viewModel.biggestRecord(from: store.exercises) {
                    Divider().overlay(.white.opacity(0.08))
                    StatRowView(
                        title: "Biggest record",
                        value: "\(biggest.value.asRecordString()) \(biggest.unit)",
                        icon: "medal.fill"
                    )
                    StatRowView(title: "Exercise", value: biggest.exerciseName, icon: "dumbbell.fill")
                }
            }
            .padding(.top, 8)
        }
    }

    private var heatmapSection: some View {
        GlassCard {
            ActivityHeatmapView(data: viewModel.heatmapData(from: store.exercises))
        }
    }

    private var activityChart: some View {
        GlassCard {
            SectionHeaderView(title: "Monthly Activity", subtitle: "Records added per month")

            let points = viewModel.monthlyActivity(from: store.exercises)
            if points.isEmpty {
                Text("No records yet")
                    .foregroundStyle(AppColors.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
            } else {
                Chart(points) { point in
                    BarMark(
                        x: .value("Month", point.month, unit: .month),
                        y: .value("Records", point.count)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AppColors.accent.opacity(0.7), AppColors.accent],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .cornerRadius(6)
                }
                .frame(height: 200)
                .padding(.top, 8)
            }
        }
    }

    private var comparisonLink: some View {
        NavigationLink {
            ExerciseComparisonView()
        } label: {
            NavigationRowCell(
                icon: "chart.xyaxis.line",
                title: "Compare Exercises",
                subtitle: "Side-by-side progress analysis"
            )
        }
        .buttonStyle(.plain)
    }

    private var recentRecordsSection: some View {
        GlassCard {
            SectionHeaderView(title: "Recent Records", subtitle: "Latest across all exercises")

            let records = Array(store.allRecordsWithExercise().prefix(10))
            if records.isEmpty {
                Text("No records yet")
                    .foregroundStyle(AppColors.secondary)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(records.enumerated()), id: \.element.id) { index, item in
                        RecentRecordCell(item: item)
                        if index < records.count - 1 {
                            Divider().overlay(.white.opacity(0.08))
                        }
                    }
                }
                .padding(.top, 8)
            }
        }
    }
}
