import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    struct CategoryWidget {
        let category: Category
        let imageName: String
        let exerciseCount: Int
        let recordCount: Int
        let bestValue: Double
        let unit: String
    }

    struct WeekDayActivity: Identifiable {
        let id = UUID()
        let label: String
        let count: Int
        let isToday: Bool
    }

    func greeting() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Good night"
        }
    }

    func motivationalSubtitle(streak: Int) -> String {
        if streak >= 7 { return "You're on fire — \(streak) day streak!" }
        if streak >= 3 { return "Keep the momentum going!" }
        if streak > 0 { return "Log a record today to extend your streak." }
        return "Start your journey — add your first record."
    }

    func recordsThisWeek(from exercises: [Exercise]) -> Int {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return exercises.flatMap(\.records).filter { $0.date >= weekAgo }.count
    }

    func recordsToday(from exercises: [Exercise]) -> Int {
        let start = Calendar.current.startOfDay(for: Date())
        return exercises.flatMap(\.records).filter { $0.date >= start }.count
    }

    func categoryWidgets(from exercises: [Exercise]) -> [CategoryWidget] {
        [
            makeWidget(for: .strength, image: "WidgetStrength", exercises: exercises),
            makeWidget(for: .cardio, image: "WidgetCardio", exercises: exercises),
            makeWidget(for: .running, image: "WidgetCardio", exercises: exercises)
        ]
    }

    func weekActivity(from exercises: [Exercise]) -> [WeekDayActivity] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let records = exercises.flatMap(\.records)
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"

        return (0..<7).reversed().map { offset in
            let day = calendar.date(byAdding: .day, value: -offset, to: today) ?? today
            let count = records.filter { calendar.isDate($0.date, inSameDayAs: day) }.count
            return WeekDayActivity(
                label: formatter.string(from: day),
                count: count,
                isToday: offset == 0
            )
        }
    }

    func latestPR(from exercises: [Exercise]) -> GlobalRecordItem? {
        exercises.flatMap { exercise in
            exercise.records.compactMap { record -> GlobalRecordItem? in
                guard AnalyticsService.isPersonalRecord(record, in: exercise) else { return nil }
                return GlobalRecordItem(
                    id: record.id,
                    exerciseID: exercise.id,
                    exerciseName: exercise.name,
                    unit: exercise.unit,
                    value: record.value,
                    date: record.date
                )
            }
        }
        .sorted { $0.date > $1.date }
        .first
    }

    func favoriteExercises(from exercises: [Exercise]) -> [Exercise] {
        exercises.filter { $0.isFavorite && $0.isArchived == false }
    }

    func topExercises(from exercises: [Exercise], limit: Int = 4) -> [Exercise] {
        exercises
            .filter { $0.isArchived == false }
            .sorted { $0.currentRecordValue > $1.currentRecordValue }
            .prefix(limit)
            .map { $0 }
    }

    private func makeWidget(for category: Category, image: String, exercises: [Exercise]) -> CategoryWidget {
        let items = exercises.filter { $0.category == category }
        let best = items.max(by: { $0.currentRecordValue < $1.currentRecordValue })
        return CategoryWidget(
            category: category,
            imageName: image,
            exerciseCount: items.count,
            recordCount: items.reduce(0) { $0 + $1.records.count },
            bestValue: best?.currentRecordValue ?? 0,
            unit: best?.unit ?? "reps"
        )
    }
}
