import SwiftUI
import Charts

struct ExerciseDetailView: View {
    @EnvironmentObject private var store: ExerciseStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ExerciseDetailViewModel()

    let exerciseID: UUID

    @State private var showExerciseEdit = false
    @State private var showRecordForm = false
    @State private var editingRecord: Record?
    @State private var showDeleteExerciseConfirmation = false
    @State private var goalReachedAlert = false
    @State private var showPRBanner = false
    @State private var prBannerMessage = ""

    private var exercise: Exercise? {
        store.exercise(id: exerciseID)
    }

    var body: some View {
        Group {
            if let exercise {
                content(exercise)
            } else {
                EmptyStateView(
                    icon: "exclamationmark.triangle",
                    title: "Not found",
                    message: "This exercise may have been deleted."
                )
                .background(AppScreenBackground())
            }
        }
    }

    @ViewBuilder
    private func content(_ exercise: Exercise) -> some View {
        ZStack(alignment: .top) {
            AppScreenBackground()

            ScrollView {
                VStack(spacing: 18) {
                    heroHeader(exercise)
                    goalsSection(exercise)
                    chartSection(exercise)
                    forecastSection(exercise)
                    achievementsSection(exercise)
                    recordsSection(exercise)
                    statsSection(exercise)
                }
                .padding(16)
                .padding(.top, showPRBanner ? 60 : 0)
            }

            if showPRBanner {
                PRBannerView(message: prBannerMessage)
                    .padding(.top, 8)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            withAnimation { showPRBanner = false }
                        }
                    }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Menu {
                    Button { store.duplicateExercise(exerciseID) } label: {
                        Label("Duplicate", systemImage: "doc.on.doc")
                    }
                    Button { showExerciseEdit = true } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    if let exportText = shareText(for: exercise) {
                        ShareLink(item: exportText) {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                    }
                    Divider()
                    Button(role: .destructive) { showDeleteExerciseConfirmation = true } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle.fill")
                        .foregroundStyle(AppColors.accent)
                }
            }
        }
        .sheet(isPresented: $showExerciseEdit) {
            ExerciseFormView(mode: .edit(exercise)) { store.updateExercise($0) }
        }
        .sheet(isPresented: $showRecordForm) {
            RecordFormView(
                mode: .create,
                lastRecord: exercise.lastRecord,
                currentBest: exercise.currentRecordValue
            ) { handleRecordSaved($0) }
        }
        .sheet(item: $editingRecord) { record in
            RecordFormView(mode: .edit(record), currentBest: exercise.currentRecordValue) {
                store.updateRecord(exerciseID: exerciseID, record: $0)
            }
        }
        .alert("Delete exercise?", isPresented: $showDeleteExerciseConfirmation) {
            Button("Delete", role: .destructive) {
                store.deleteExercise(exerciseID)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
        .alert("Goal reached!", isPresented: $goalReachedAlert) {
            Button("Great") {}
        } message: {
            Text("You reached your target for this exercise.")
        }
    }

    private func handleRecordSaved(_ record: Record) {
        let result = store.addRecord(exerciseID: exerciseID, record: record)
        if result.isNewPR {
            HapticService.success()
            prBannerMessage = "New personal record! \(record.value.asRecordString())"
            withAnimation { showPRBanner = true }
        }
        if result.reachedGoal || result.reachedPeriodicGoal {
            goalReachedAlert = true
        }
    }

    private func heroHeader(_ exercise: Exercise) -> some View {
        GlassCard(accentBorder: true) {
            HStack(alignment: .top, spacing: 16) {
                ExerciseIconBadge(iconName: exercise.iconName, size: 64)

                VStack(alignment: .leading, spacing: 6) {
                    Text(exercise.name)
                        .font(.title2.bold())
                        .foregroundStyle(AppColors.text)

                    Text(exercise.category.title)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(AppColors.accent.opacity(0.15), in: Capsule())

                    Text("Best on \(Formatters.shortDate.string(from: exercise.currentRecordDate))")
                        .font(.caption)
                        .foregroundStyle(AppColors.secondary)
                        .padding(.top, 4)
                }

                Spacer()

                if let goal = exercise.goal, goal > 0 {
                    ProgressRingView(
                        progress: min(exercise.currentRecordValue / goal, 1),
                        lineWidth: 6,
                        size: 56
                    )
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(exercise.currentRecordValue.asRecordString())
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(AppColors.accent)
                Text(exercise.unit)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppColors.accent.opacity(0.8))
            }
            .padding(.top, 8)
        }
    }

    @ViewBuilder
    private func goalsSection(_ exercise: Exercise) -> some View {
        if let goal = exercise.goal, goal > 0 {
            GlassCard {
                GoalProgressBar(
                    title: "Lifetime Goal",
                    current: exercise.currentRecordValue,
                    target: goal,
                    unit: exercise.unit
                )
            }
        }

        if let target = exercise.periodicGoalValue, target > 0 {
            GlassCard {
                GoalProgressBar(
                    title: "Periodic Goal",
                    current: exercise.currentRecordValue,
                    target: target,
                    unit: exercise.unit,
                    deadline: exercise.periodicGoalDeadline.map {
                        "Deadline: \(Formatters.shortDate.string(from: $0))"
                    }
                )
            }
        }
    }

    private func chartSection(_ exercise: Exercise) -> some View {
        GlassCard {
            SectionHeaderView(title: "Progress Chart", subtitle: "Track your improvement")

            Picker("Chart", selection: $viewModel.chartMode) {
                ForEach(ExerciseDetailViewModel.ChartMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.top, 8)

            let records = viewModel.chartRecords(for: exercise)
            if records.isEmpty {
                Text("No records yet")
                    .foregroundStyle(AppColors.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
            } else {
                let forecast = AnalyticsService.trendForecast(for: exercise)
                Chart {
                    ForEach(records) { item in
                        AreaMark(
                            x: .value("Date", item.date),
                            y: .value("Value", item.value)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.accent.opacity(0.3), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                        LineMark(
                            x: .value("Date", item.date),
                            y: .value("Value", item.value)
                        )
                        .foregroundStyle(AppColors.accent)
                        .lineStyle(StrokeStyle(lineWidth: 2.5))

                        PointMark(
                            x: .value("Date", item.date),
                            y: .value("Value", item.value)
                        )
                        .foregroundStyle(AppColors.accent)
                        .symbolSize(40)
                    }
                    if let trend = forecast {
                        ForEach(trend.trendPoints, id: \.date) { point in
                            LineMark(
                                x: .value("Date", point.date),
                                y: .value("Trend", point.value)
                            )
                            .foregroundStyle(.white.opacity(0.45))
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) {
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(.white.opacity(0.1))
                        AxisValueLabel()
                            .foregroundStyle(AppColors.secondary)
                    }
                }
                .frame(height: 220)
                .padding(.top, 8)
            }
        }
    }

    @ViewBuilder
    private func forecastSection(_ exercise: Exercise) -> some View {
        if let text = viewModel.forecastText(for: exercise) {
            GlassCard {
                HStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.title3)
                        .foregroundStyle(AppColors.accent)
                        .frame(width: 40, height: 40)
                        .background(AppColors.accent.opacity(0.12), in: Circle())
                    Text(text)
                        .font(.subheadline)
                        .foregroundStyle(AppColors.text)
                    Spacer()
                }
            }
        }
    }

    private func achievementsSection(_ exercise: Exercise) -> some View {
        GlassCard {
            SectionHeaderView(
                title: "Achievements",
                subtitle: "\(viewModel.achievements(for: exercise, allExercises: store.exercises).filter(\.isUnlocked).count) unlocked"
            )

            let achievements = viewModel.achievements(for: exercise, allExercises: store.exercises)
            VStack(spacing: 4) {
                ForEach(Array(achievements.enumerated()), id: \.offset) { index, item in
                    AchievementCell(achievement: item)
                    if index < achievements.count - 1 {
                        Divider().overlay(.white.opacity(0.08))
                    }
                }
            }
            .padding(.top, 8)
        }
    }

    private func recordsSection(_ exercise: Exercise) -> some View {
        GlassCard {
            SectionHeaderView(
                title: "Record History",
                subtitle: "\(viewModel.filteredRecords(for: exercise).count) shown",
                actionTitle: "Add",
                action: { showRecordForm = true }
            )

            HStack(spacing: 8) {
                FilterChip(
                    "Filters",
                    icon: "line.3.horizontal.decrease",
                    isSelected: viewModel.showFilters
                ) {
                    withAnimation { viewModel.showFilters.toggle() }
                }
                if viewModel.personalRecordsOnly {
                    FilterChip("PR only", icon: "trophy.fill", isSelected: true) {
                        viewModel.personalRecordsOnly = false
                    }
                }
            }
            .padding(.top, 4)

            if viewModel.showFilters {
                recordFilters(exercise)
                    .padding(.top, 8)
            }

            let filtered = viewModel.filteredRecords(for: exercise)
            if filtered.isEmpty {
                Text("No records match filters")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 10) {
                    ForEach(filtered) { record in
                        RecordCardCell(
                            record: record,
                            unit: exercise.unit,
                            isPR: AnalyticsService.isPersonalRecord(record, in: exercise)
                        )
                        .contextMenu {
                            Button("Edit") { editingRecord = record }
                            Button("Delete", role: .destructive) {
                                store.deleteRecord(exerciseID: exerciseID, recordID: record.id)
                            }
                        }
                    }
                }
                .padding(.top, 8)
            }
        }
    }

    private func recordFilters(_ exercise: Exercise) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle("Personal records only", isOn: $viewModel.personalRecordsOnly)
                .tint(AppColors.accent)
                .foregroundStyle(AppColors.text)

            let tags = Array(Set(exercise.records.flatMap(\.tags))).sorted()
            if tags.isEmpty == false {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip("All tags", isSelected: viewModel.selectedTag == nil) {
                            viewModel.selectedTag = nil
                        }
                        ForEach(tags, id: \.self) { tag in
                            FilterChip(tag, isSelected: viewModel.selectedTag == tag) {
                                viewModel.selectedTag = tag
                            }
                        }
                    }
                }
            }

            Toggle("From date", isOn: $viewModel.useFromDateFilter)
                .tint(AppColors.accent)
                .foregroundStyle(AppColors.text)
            if viewModel.useFromDateFilter {
                DatePicker("From", selection: Binding(
                    get: { viewModel.filterFromDate ?? Date() },
                    set: { viewModel.filterFromDate = $0 }
                ), displayedComponents: .date)
            }

            Toggle("To date", isOn: $viewModel.useToDateFilter)
                .tint(AppColors.accent)
                .foregroundStyle(AppColors.text)
            if viewModel.useToDateFilter {
                DatePicker("To", selection: Binding(
                    get: { viewModel.filterToDate ?? Date() },
                    set: { viewModel.filterToDate = $0 }
                ), displayedComponents: .date)
            }

            Button("Clear all filters") {
                viewModel.selectedTag = nil
                viewModel.filterFromDate = nil
                viewModel.filterToDate = nil
                viewModel.useFromDateFilter = false
                viewModel.useToDateFilter = false
                viewModel.personalRecordsOnly = false
            }
            .font(.caption.bold())
            .foregroundStyle(AppColors.accent)
        }
        .font(.subheadline)
        .padding(12)
        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
    }

    private func statsSection(_ exercise: Exercise) -> some View {
        let period = AnalyticsService.periodStats(for: exercise)
        return GlassCard {
            SectionHeaderView(title: "Statistics")

            VStack(spacing: 12) {
                StatRowView(title: "Total records", value: "\(exercise.records.count)", icon: "list.bullet")
                Divider().overlay(.white.opacity(0.08))
                StatRowView(title: "Best month", value: viewModel.bestMonth(for: exercise), icon: "calendar")
                StatRowView(title: "Best week", value: period.bestWeek, icon: "calendar.badge.clock")
                StatRowView(title: "Best quarter", value: period.bestQuarter, icon: "chart.bar")
                Divider().overlay(.white.opacity(0.08))
                StatRowView(title: "Avg progress (30d)", value: "\(period.avgProgress30Days.asRecordString())%", icon: "arrow.up.right")
                StatRowView(title: "Avg progress (90d)", value: "\(period.avgProgress90Days.asRecordString())%", icon: "arrow.up.right.circle")
            }
            .padding(.top, 8)
        }
    }

    private func shareText(for exercise: Exercise) -> String? {
        guard exercise.records.isEmpty == false else { return nil }
        var text = "\(exercise.name)\n"
        text += "Category: \(exercise.category.title)\n"
        text += "Current best: \(exercise.currentRecordValue.asRecordString()) \(exercise.unit)\n\n"
        text += "Records:\n"
        for record in exercise.records.sorted(by: { $0.date > $1.date }) {
            text += "- \(record.value.asRecordString()) \(exercise.unit), \(Formatters.shortDate.string(from: record.date))"
            if let note = record.note, note.isEmpty == false { text += ", note: \(note)" }
            if record.tags.isEmpty == false { text += ", tags: \(record.tags.joined(separator: ", "))" }
            text += "\n"
        }
        return text
    }
}
