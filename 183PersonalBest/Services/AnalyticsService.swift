import Foundation

struct StreakInfo {
    let currentDayStreak: Int
    let currentWeekStreak: Int
    let longestDayStreak: Int
}

struct HeatmapDay: Identifiable {
    let id: Date
    let date: Date
    let count: Int
}

struct TrendForecast {
    let weeklyGrowthRate: Double
    let weeksToGoal: Int?
    let trendPoints: [(date: Date, value: Double)]
}

struct PeriodStats {
    let bestWeek: String
    let bestQuarter: String
    let avgProgress30Days: Double
    let avgProgress90Days: Double
}

enum AnalyticsService {
    private static let calendar = Calendar.current

    static func allRecordDates(from exercises: [Exercise]) -> Set<Date> {
        let days = exercises.flatMap(\.records).map { calendar.startOfDay(for: $0.date) }
        return Set(days)
    }

    static func streakInfo(from exercises: [Exercise]) -> StreakInfo {
        let days = allRecordDates(from: exercises).sorted(by: >)
        guard days.isEmpty == false else {
            return StreakInfo(currentDayStreak: 0, currentWeekStreak: 0, longestDayStreak: 0)
        }

        let currentDay = dayStreak(from: days)
        let longest = longestDayStreak(from: days.sorted())
        let weekStreak = weekStreakCount(from: exercises)
        return StreakInfo(currentDayStreak: currentDay, currentWeekStreak: weekStreak, longestDayStreak: longest)
    }

    static func heatmapData(from exercises: [Exercise], weeks: Int = 12) -> [HeatmapDay] {
        let records = exercises.flatMap(\.records)
        let grouped = Dictionary(grouping: records) { calendar.startOfDay(for: $0.date) }
        let today = calendar.startOfDay(for: Date())
        guard let start = calendar.date(byAdding: .day, value: -(weeks * 7 - 1), to: today) else { return [] }

        var result: [HeatmapDay] = []
        var day = start
        while day <= today {
            result.append(HeatmapDay(id: day, date: day, count: grouped[day]?.count ?? 0))
            day = calendar.date(byAdding: .day, value: 1, to: day) ?? day
        }
        return result
    }

    static func isPersonalRecord(_ record: Record, in exercise: Exercise) -> Bool {
        let sorted = exercise.records.sorted {
            if $0.date != $1.date { return $0.date < $1.date }
            return $0.createdAt < $1.createdAt
        }
        var runningMax = 0.0
        for item in sorted {
            if item.id == record.id {
                return item.value > runningMax
            }
            runningMax = max(runningMax, item.value)
        }
        return false
    }

    static func personalRecords(in exercise: Exercise) -> [Record] {
        exercise.records
            .sorted { $0.date < $1.date }
            .filter { isPersonalRecord($0, in: exercise) }
    }

    static func prCountInLastWeek(for exercise: Exercise) -> Int {
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return exercise.records.filter { $0.date >= weekAgo && isPersonalRecord($0, in: exercise) }.count
    }

    static func yearProgress(for exercise: Exercise) -> Double {
        let yearAgo = calendar.date(byAdding: .year, value: -1, to: Date()) ?? Date()
        let oldRecords = exercise.records.filter { $0.date <= yearAgo }.sorted { $0.date < $1.date }
        let recentBest = exercise.currentRecordValue
        guard let oldBest = oldRecords.map(\.value).max(), oldBest > 0 else { return 0 }
        return ((recentBest - oldBest) / oldBest) * 100
    }

    static func workoutDayStreak(from exercises: [Exercise]) -> Int {
        dayStreak(from: allRecordDates(from: exercises).sorted(by: >))
    }

    static func allCategoriesWithRecords(_ exercises: [Exercise]) -> Bool {
        let categoriesWithRecords = Set(exercises.filter { $0.records.isEmpty == false }.map(\.category))
        return categoriesWithRecords.count == Category.allCases.count
    }

    static func periodStats(for exercise: Exercise) -> PeriodStats {
        PeriodStats(
            bestWeek: bestPeriodLabel(for: exercise, component: .weekOfYear),
            bestQuarter: bestQuarterLabel(for: exercise),
            avgProgress30Days: averageProgress(for: exercise, days: 30),
            avgProgress90Days: averageProgress(for: exercise, days: 90)
        )
    }

    static func trendForecast(for exercise: Exercise) -> TrendForecast? {
        let sorted = exercise.records.sorted { $0.date < $1.date }
        guard sorted.count >= 2 else { return nil }

        let points = sorted.map { (date: $0.date, value: $0.value) }
        let n = Double(points.count)
        let xValues = points.enumerated().map { Double($0.offset) }
        let yValues = points.map(\.value)
        let xMean = xValues.reduce(0, +) / n
        let yMean = yValues.reduce(0, +) / n

        var numerator = 0.0
        var denominator = 0.0
        for i in 0..<points.count {
            numerator += (xValues[i] - xMean) * (yValues[i] - yMean)
            denominator += pow(xValues[i] - xMean, 2)
        }
        guard denominator != 0 else { return nil }

        let slope = numerator / denominator
        let intercept = yMean - slope * xMean
        let trendPoints = points.enumerated().map { index, point in
            (date: point.date, value: intercept + slope * Double(index))
        }

        let weeklyGrowth = slope * 7
        var weeksToGoal: Int?
        if let goal = exercise.goal, slope > 0, exercise.currentRecordValue < goal {
            let remaining = goal - exercise.currentRecordValue
            weeksToGoal = Int(ceil(remaining / (slope * 7)))
        }

        return TrendForecast(weeklyGrowthRate: weeklyGrowth, weeksToGoal: weeksToGoal, trendPoints: trendPoints)
    }

    static func normalizedProgressSeries(for exercise: Exercise) -> [(date: Date, percent: Double)] {
        let sorted = exercise.records.sorted { $0.date < $1.date }
        guard let baseline = sorted.first?.value, baseline > 0 else { return [] }
        return sorted.map { ($0.date, (($0.value - baseline) / baseline) * 100) }
    }

    static func categoryProgressTable(from exercises: [Exercise]) -> [(category: Category, exercises: Int, records: Int, bestValue: Double)] {
        Category.allCases.map { category in
            let items = exercises.filter { $0.category == category }
            let records = items.reduce(0) { $0 + $1.records.count }
            let best = items.map(\.currentRecordValue).max() ?? 0
            return (category, items.count, records, best)
        }
    }

    // MARK: - Private

    private static func dayStreak(from sortedDescending: [Date]) -> Int {
        guard let first = sortedDescending.first else { return 0 }
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        guard first == today || first == yesterday else { return 0 }

        var streak = 0
        var expected = first
        for day in sortedDescending {
            if day == expected {
                streak += 1
                expected = calendar.date(byAdding: .day, value: -1, to: expected) ?? expected
            } else if day < expected {
                break
            }
        }
        return streak
    }

    private static func longestDayStreak(from sortedAscending: [Date]) -> Int {
        guard sortedAscending.isEmpty == false else { return 0 }
        var longest = 1
        var current = 1
        for i in 1..<sortedAscending.count {
            let prev = sortedAscending[i - 1]
            let next = sortedAscending[i]
            if let gap = calendar.dateComponents([.day], from: prev, to: next).day, gap == 1 {
                current += 1
                longest = max(longest, current)
            } else {
                current = 1
            }
        }
        return longest
    }

    private static func weekStreakCount(from exercises: [Exercise]) -> Int {
        let weeks = Set(exercises.flatMap(\.records).map { weekStart(for: $0.date) })
        let sorted = weeks.sorted(by: >)
        guard let first = sorted.first else { return 0 }

        let thisWeek = weekStart(for: Date())
        let lastWeek = calendar.date(byAdding: .weekOfYear, value: -1, to: thisWeek) ?? thisWeek
        guard first == thisWeek || first == lastWeek else { return 0 }

        var streak = 0
        var expected = first
        for week in sorted {
            if week == expected {
                streak += 1
                expected = calendar.date(byAdding: .weekOfYear, value: -1, to: expected) ?? expected
            } else if week < expected {
                break
            }
        }
        return streak
    }

    private static func weekStart(for date: Date) -> Date {
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return calendar.date(from: components) ?? calendar.startOfDay(for: date)
    }

    private static func bestPeriodLabel(for exercise: Exercise, component: Calendar.Component) -> String {
        let grouped = Dictionary(grouping: exercise.records) {
            calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: $0.date)
        }
        guard let best = grouped.max(by: { $0.value.count < $1.value.count })?.key else { return "No data" }
        var comps = DateComponents()
        comps.yearForWeekOfYear = best.yearForWeekOfYear
        comps.weekOfYear = best.weekOfYear
        guard let date = calendar.date(from: comps) else { return "No data" }
        let formatter = DateFormatter()
        formatter.dateFormat = "'Week' w, yyyy"
        return formatter.string(from: date)
    }

    private static func bestQuarterLabel(for exercise: Exercise) -> String {
        let grouped = Dictionary(grouping: exercise.records) {
            let month = calendar.component(.month, from: $0.date)
            let quarter = (month - 1) / 3 + 1
            let year = calendar.component(.year, from: $0.date)
            return "\(year)-Q\(quarter)"
        }
        guard let best = grouped.max(by: { $0.value.count < $1.value.count })?.key else { return "No data" }
        return best
    }

    private static func averageProgress(for exercise: Exercise, days: Int) -> Double {
        let cutoff = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let sorted = exercise.records.filter { $0.date >= cutoff }.sorted { $0.date < $1.date }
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
}
