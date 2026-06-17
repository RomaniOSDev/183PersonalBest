import Foundation
import Combine

@MainActor
final class StatsViewModel: ObservableObject {
    struct ActivityPoint: Identifiable {
        let id = UUID()
        let month: Date
        let count: Int
    }

    func mostPopularExercise(from exercises: [Exercise]) -> Exercise? {
        exercises.max { $0.records.count < $1.records.count }
    }

    func biggestRecord(from exercises: [Exercise]) -> GlobalRecordItem? {
        exercises.flatMap { exercise in
            exercise.records.map {
                GlobalRecordItem(
                    id: $0.id,
                    exerciseID: exercise.id,
                    exerciseName: exercise.name,
                    unit: exercise.unit,
                    value: $0.value,
                    date: $0.date
                )
            }
        }.max { $0.value < $1.value }
    }

    func monthlyActivity(from exercises: [Exercise]) -> [ActivityPoint] {
        let records = exercises.flatMap(\.records)
        let grouped = Dictionary(grouping: records) {
            Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: $0.date)) ?? Date()
        }

        return grouped
            .map { ActivityPoint(month: $0.key, count: $0.value.count) }
            .sorted { $0.month < $1.month }
    }

    func streakInfo(from exercises: [Exercise]) -> StreakInfo {
        AnalyticsService.streakInfo(from: exercises)
    }

    func heatmapData(from exercises: [Exercise]) -> [HeatmapDay] {
        AnalyticsService.heatmapData(from: exercises)
    }

    func categoryTable(from exercises: [Exercise]) -> [(category: Category, exercises: Int, records: Int, bestValue: Double)] {
        AnalyticsService.categoryProgressTable(from: exercises)
    }
}
