import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: ExerciseStore
    @EnvironmentObject private var tabCoordinator: TabCoordinator
    @StateObject private var viewModel = HomeViewModel()

    @State private var showAddExercise = false
    @State private var showTemplates = false
    @State private var quickRecordExercise: Exercise?

    private var streaks: StreakInfo {
        AnalyticsService.streakInfo(from: store.exercises)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppScreenBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 22) {
                        HomeHeroBanner(
                            greeting: viewModel.greeting(),
                            subtitle: viewModel.motivationalSubtitle(streak: streaks.currentDayStreak),
                            streak: streaks.currentDayStreak
                        )

                        statsRow
                        quickActions
                        widgetsGrid
                        weekActivitySection

                        if let pr = viewModel.latestPR(from: store.exercises) {
                            prSection(pr)
                        }

                        favoritesSection
                        topExercisesSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(Date().formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddExercise = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
            .navigationDestination(for: UUID.self) { id in
                ExerciseDetailView(exerciseID: id)
            }
            .sheet(isPresented: $showAddExercise) {
                ExerciseFormView(mode: .create) { store.addExercise($0) }
            }
            .sheet(isPresented: $showTemplates) {
                ExerciseTemplatesView { store.addExercisesFromTemplates($0) }
            }
            .sheet(item: $quickRecordExercise) { exercise in
                QuickRecordSheet(exercise: exercise) { record in
                    store.addRecord(exerciseID: exercise.id, record: record)
                }
            }
        }
    }

    // MARK: - Sections

    private var statsRow: some View {
        HStack(spacing: 10) {
            MetricTile(
                icon: "figure.strengthtraining.traditional",
                title: "Exercises",
                value: "\(store.activeExercises.count)"
            )
            MetricTile(
                icon: "flame.fill",
                title: "Streak",
                value: "\(streaks.currentDayStreak)d",
                accent: true
            )
            MetricTile(
                icon: "calendar.badge.plus",
                title: "This week",
                value: "\(viewModel.recordsThisWeek(from: store.exercises))"
            )
        }
    }

    private var quickActions: some View {
        GlassCard {
            SectionHeaderView(title: "Quick Actions", subtitle: "Jump right in")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    HomeQuickAction(icon: "plus", title: "Exercise", color: AppColors.accent) {
                        showAddExercise = true
                    }
                    HomeQuickAction(icon: "bolt.fill", title: "Record", color: .orange) {
                        if let first = store.activeExercises.first {
                            quickRecordExercise = first
                        } else {
                            showAddExercise = true
                        }
                    }
                    HomeQuickAction(icon: "square.grid.2x2", title: "Templates", color: .blue) {
                        showTemplates = true
                    }
                    HomeQuickAction(icon: "chart.xyaxis.line", title: "Stats", color: .purple) {
                        tabCoordinator.select(.stats)
                    }
                    HomeQuickAction(icon: "list.bullet", title: "All", color: AppColors.secondary) {
                        tabCoordinator.select(.exercises)
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    private var widgetsGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(
                title: "Focus Areas",
                subtitle: "Your category highlights",
                actionTitle: "See all",
                action: { tabCoordinator.select(.exercises) }
            )

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                let widgets = viewModel.categoryWidgets(from: store.exercises)
                HomeImageWidget(
                    imageName: "WidgetStrength",
                    title: "Strength",
                    value: widgets[0].bestValue > 0 ? widgets[0].bestValue.asRecordString() : "—",
                    subtitle: "\(widgets[0].recordCount) records"
                ) { tabCoordinator.select(.exercises) }

                HomeImageWidget(
                    imageName: "WidgetCardio",
                    title: "Cardio",
                    value: widgets[1].bestValue > 0 ? widgets[1].bestValue.asRecordString() : "—",
                    subtitle: "\(widgets[1].recordCount) records"
                ) { tabCoordinator.select(.stats) }

                HomeImageWidget(
                    imageName: "WidgetStreak",
                    title: "Day Streak",
                    value: "\(streaks.currentDayStreak)",
                    subtitle: "Best: \(streaks.longestDayStreak) days"
                ) { tabCoordinator.select(.stats) }

                HomeImageWidget(
                    imageName: "WidgetStrength",
                    title: "Today",
                    value: "\(viewModel.recordsToday(from: store.exercises))",
                    subtitle: "Records logged"
                ) { tabCoordinator.select(.exercises) }
            }
        }
    }

    private var weekActivitySection: some View {
        GlassCard {
            SectionHeaderView(
                title: "This Week",
                subtitle: "Daily activity",
                actionTitle: "Full stats",
                action: { tabCoordinator.select(.stats) }
            )
            HomeWeekActivityBar(days: viewModel.weekActivity(from: store.exercises))
                .padding(.top, 8)
        }
    }

    private func prSection(_ item: GlobalRecordItem) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: "Personal Best", subtitle: "Your latest achievement")
            HomePRHighlight(item: item)
        }
    }

    @ViewBuilder
    private var favoritesSection: some View {
        let favorites = viewModel.favoriteExercises(from: store.exercises)
        if favorites.isEmpty == false {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeaderView(
                    title: "Favorites",
                    subtitle: "Pinned exercises",
                    actionTitle: "Manage",
                    action: { tabCoordinator.select(.exercises) }
                )

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(favorites) { exercise in
                            NavigationLink(value: exercise.id) {
                                HomeFavoriteCard(exercise: exercise)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var topExercisesSection: some View {
        let top = viewModel.topExercises(from: store.exercises)
        if top.isEmpty == false {
            GlassCard {
                SectionHeaderView(
                    title: "Top Performances",
                    subtitle: "Highest current records",
                    actionTitle: "View all",
                    action: { tabCoordinator.select(.exercises) }
                )

                VStack(spacing: 10) {
                    ForEach(Array(top.enumerated()), id: \.element.id) { index, exercise in
                        NavigationLink(value: exercise.id) {
                            HStack(spacing: 14) {
                                Text("#\(index + 1)")
                                    .font(.caption.bold())
                                    .foregroundStyle(AppColors.accent)
                                    .frame(width: 28)

                                ExerciseIconBadge(iconName: exercise.iconName, size: 36)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(exercise.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(AppColors.text)
                                    Text(exercise.category.title)
                                        .font(.caption2)
                                        .foregroundStyle(AppColors.secondary)
                                }

                                Spacer()

                                Text("\(exercise.currentRecordValue.asRecordString())")
                                    .font(.headline)
                                    .foregroundStyle(AppColors.accent)
                            }
                            .padding(.vertical, 6)
                        }
                        .buttonStyle(.plain)

                        if index < top.count - 1 {
                            Divider().overlay(.white.opacity(0.08))
                        }
                    }
                }
                .padding(.top, 4)
            }
        } else {
            EmptyStateView(
                icon: "house.fill",
                title: "Welcome home",
                message: "Add exercises to see your dashboard come alive.",
                actionTitle: "Get started",
                action: { showTemplates = true }
            )
        }
    }
}
