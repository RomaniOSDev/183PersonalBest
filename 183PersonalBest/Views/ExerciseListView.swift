import SwiftUI

struct ExerciseListView: View {
    @EnvironmentObject private var store: ExerciseStore
    @StateObject private var viewModel = ExerciseListViewModel()
    @State private var showForm = false
    @State private var showTemplates = false
    @State private var pendingDelete: Exercise?
    @State private var quickRecordExercise: Exercise?
    @State private var showQuickPRAlert = false

    private var visibleExercises: [Exercise] {
        viewModel.filteredExercises(from: store.exercises)
    }

    private var streaks: StreakInfo {
        AnalyticsService.streakInfo(from: store.exercises)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppScreenBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        summaryHeader
                        filterBar
                        exerciseList
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Exercises")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showTemplates = true
                    } label: {
                        Image(systemName: "square.grid.2x2.fill")
                            .foregroundStyle(AppColors.accent)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showForm = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Search exercises")
            .navigationDestination(for: UUID.self) { id in
                ExerciseDetailView(exerciseID: id)
            }
            .sheet(isPresented: $showForm) {
                ExerciseFormView(mode: .create) { store.addExercise($0) }
            }
            .sheet(isPresented: $showTemplates) {
                ExerciseTemplatesView { store.addExercisesFromTemplates($0) }
            }
            .sheet(item: $quickRecordExercise) { exercise in
                QuickRecordSheet(exercise: exercise) { record in
                    let result = store.addRecord(exerciseID: exercise.id, record: record)
                    if result.isNewPR { showQuickPRAlert = true }
                    return result
                }
            }
            .alert("New personal record!", isPresented: $showQuickPRAlert) {
                Button("Great") {}
            } message: {
                Text("You set a new best. Keep going!")
            }
            .alert("Delete exercise?", isPresented: deleteAlertBinding, presenting: pendingDelete) { exercise in
                Button("Delete", role: .destructive) {
                    store.deleteExercise(exercise.id)
                    pendingDelete = nil
                }
                Button("Cancel", role: .cancel) { pendingDelete = nil }
            } message: { exercise in
                Text("This will remove \(exercise.name) and all records.")
            }
        }
    }

    private var deleteAlertBinding: Binding<Bool> {
        Binding(
            get: { pendingDelete != nil },
            set: { if $0 == false { pendingDelete = nil } }
        )
    }

    private var summaryHeader: some View {
        HStack(spacing: 12) {
            MetricTile(
                icon: "figure.strengthtraining.traditional",
                title: "Exercises",
                value: "\(store.activeExercises.count)"
            )
            MetricTile(
                icon: "list.bullet.clipboard",
                title: "Records",
                value: "\(store.exercises.reduce(0) { $0 + $1.records.count })",
                accent: true
            )
            MetricTile(
                icon: "flame.fill",
                title: "Day streak",
                value: "\(streaks.currentDayStreak)"
            )
        }
        .padding(.top, 4)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Menu {
                    ForEach(ExerciseListViewModel.SortOption.allCases) { option in
                        Button {
                            viewModel.sortOption = option
                        } label: {
                            HStack {
                                Text(option.title)
                                if viewModel.sortOption == option {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.caption.bold())
                        Text(viewModel.sortOption.title)
                            .font(.subheadline.weight(.semibold))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .foregroundStyle(AppColors.text)
                    .background(.white.opacity(0.08), in: Capsule())
                    .overlay { Capsule().stroke(.white.opacity(0.12), lineWidth: 1) }
                }

                FilterChip(
                    "Favorites",
                    icon: "heart.fill",
                    isSelected: viewModel.showFavoritesOnly
                ) {
                    viewModel.showFavoritesOnly.toggle()
                }

                FilterChip(
                    "Archived",
                    icon: "archivebox.fill",
                    isSelected: viewModel.showArchived
                ) {
                    viewModel.showArchived.toggle()
                }
            }
        }
    }

    @ViewBuilder
    private var exerciseList: some View {
        if visibleExercises.isEmpty {
            EmptyStateView(
                icon: viewModel.showArchived ? "archivebox" : "dumbbell.fill",
                title: viewModel.showArchived ? "No archived exercises" : "No exercises yet",
                message: viewModel.showArchived
                    ? "Archived exercises will appear here."
                    : "Add your first exercise or pick a template to get started.",
                actionTitle: viewModel.showArchived ? nil : "Add Exercise",
                action: viewModel.showArchived ? nil : { showForm = true }
            )
        } else {
            LazyVStack(spacing: 12) {
                ForEach(visibleExercises) { exercise in
                    NavigationLink(value: exercise.id) {
                        ExerciseCardCell(exercise: exercise) {
                            store.toggleFavorite(exercise.id)
                            HapticService.lightImpact()
                        }
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button("Quick add record") { quickRecordExercise = exercise }
                        Button(exercise.isPinned ? "Unpin" : "Pin") { store.togglePin(exercise.id) }
                        Button("Duplicate") { store.duplicateExercise(exercise.id) }
                        Button(exercise.isArchived ? "Unarchive" : "Archive") {
                            store.setArchived(exercise.id, archived: !exercise.isArchived)
                        }
                        Button("Delete", role: .destructive) { pendingDelete = exercise }
                    }
                    .simultaneousGesture(
                        LongPressGesture(minimumDuration: 0.5).onEnded { _ in
                            quickRecordExercise = exercise
                            HapticService.lightImpact()
                        }
                    )
                }
            }
        }
    }
}
