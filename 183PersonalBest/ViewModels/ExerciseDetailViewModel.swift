import Foundation
import Combine

@MainActor
final class ExerciseDetailViewModel: ObservableObject {
    enum ChartMode: String, CaseIterable, Identifiable {
        case allRecords
        case topTen

        var id: String { rawValue }

        var title: String {
            switch self {
            case .allRecords: return "All Records"
            case .topTen: return "Top 10"
            }
        }
    }

    @Published var chartMode: ChartMode = .allRecords
    @Published var selectedTag: String?
    @Published var filterFromDate: Date?
    @Published var filterToDate: Date?
    @Published var useFromDateFilter = false
    @Published var useToDateFilter = false
    @Published var personalRecordsOnly = false
    @Published var showFilters = false

    func chartRecords(for exercise: Exercise) -> [Record] {
        switch chartMode {
        case .allRecords:
            return exercise.records.sorted { $0.date < $1.date }
        case .topTen:
            return exercise.records
                .sorted { $0.value > $1.value }
                .prefix(10)
                .sorted { $0.date < $1.date }
        }
    }

    func filteredRecords(for exercise: Exercise) -> [Record] {
        var result = exercise.records

        if personalRecordsOnly {
            result = AnalyticsService.personalRecords(in: exercise)
        }

        if let tag = selectedTag, tag.isEmpty == false {
            result = result.filter { $0.tags.contains(tag) }
        }

        if useFromDateFilter, let from = filterFromDate {
            result = result.filter { $0.date >= from }
        }

        if useToDateFilter, let to = filterToDate {
            let endOfDay = Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: to) ?? to
            result = result.filter { $0.date <= endOfDay }
        }

        return result.sorted { $0.date > $1.date }
    }

    func achievements(for exercise: Exercise, allExercises: [Exercise]) -> [Achievement] {
        let hasFirst = exercise.records.isEmpty == false
        let hasStable = exercise.records.count >= 5

        let progress10: Bool = {
            let sorted = exercise.records.sorted { $0.date < $1.date }
            guard let first = sorted.first?.value, let current = sorted.last?.value, first > 0 else { return false }
            return ((current - first) / first) >= 0.1
        }()

        let machine: Bool = {
            guard let goal = exercise.goal else { return false }
            return exercise.currentRecordValue >= goal
        }()

        let top3: Bool = {
            let values = allExercises
                .map(\.currentRecordValue)
                .filter { $0 > 0 }
                .sorted(by: >)
            guard values.isEmpty == false else { return false }
            let top = Array(values.prefix(3))
            return top.contains(exercise.currentRecordValue) && exercise.currentRecordValue > 0
        }()

        let threePRsWeek = AnalyticsService.prCountInLastWeek(for: exercise) >= 3
        let yearProgress20 = AnalyticsService.yearProgress(for: exercise) >= 20
        let tenDayStreak = AnalyticsService.workoutDayStreak(from: [exercise]) >= 10
        let allCategories = AnalyticsService.allCategoriesWithRecords(allExercises)

        return [
            Achievement(emoji: "🏅", title: "First Record", isUnlocked: hasFirst),
            Achievement(emoji: "🏅", title: "Progress +10%", isUnlocked: progress10),
            Achievement(emoji: "🏅", title: "Consistency", isUnlocked: hasStable),
            Achievement(emoji: "🏅", title: "Machine", isUnlocked: machine),
            Achievement(emoji: "🏅", title: "Top-3", isUnlocked: top3),
            Achievement(emoji: "🔥", title: "3 PRs in a Week", isUnlocked: threePRsWeek),
            Achievement(emoji: "📈", title: "+20% in a Year", isUnlocked: yearProgress20),
            Achievement(emoji: "💪", title: "10-Day Streak", isUnlocked: tenDayStreak),
            Achievement(emoji: "🌍", title: "All Categories", isUnlocked: allCategories)
        ]
    }

    func bestMonth(for exercise: Exercise) -> String {
        let grouped = Dictionary(grouping: exercise.records) {
            Calendar.current.dateComponents([.year, .month], from: $0.date)
        }
        guard let best = grouped.max(by: { $0.value.count < $1.value.count }) else {
            return "No data"
        }

        var components = DateComponents()
        components.year = best.key.year
        components.month = best.key.month
        guard let date = Calendar.current.date(from: components) else { return "No data" }

        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: date)
    }

    func averageProgress(for exercise: Exercise) -> Double {
        let sorted = exercise.records.sorted { $0.date < $1.date }
        guard sorted.count > 1 else { return 0 }
        var percentages: [Double] = []
        for index in 1..<sorted.count {
            let previous = sorted[index - 1].value
            let current = sorted[index].value
            guard previous != 0 else { continue }
            percentages.append(((current - previous) / previous) * 100)
        }
        guard percentages.isEmpty == false else { return 0 }
        return percentages.reduce(0, +) / Double(percentages.count)
    }

    func forecastText(for exercise: Exercise) -> String? {
        guard let forecast = AnalyticsService.trendForecast(for: exercise) else { return nil }
        if let weeks = forecast.weeksToGoal {
            return String(format: "At current pace: goal in ~%d weeks (+%.1f/week)", weeks, forecast.weeklyGrowthRate)
        }
        return String(format: "Trend: +%.1f per week", forecast.weeklyGrowthRate)
    }
}
