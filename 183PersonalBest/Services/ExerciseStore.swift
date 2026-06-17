import Foundation
import Combine

struct ExportPayload: Codable {
    var exercises: [Exercise]
}

struct GlobalRecordItem: Identifiable {
    let id: UUID
    let exerciseID: UUID
    let exerciseName: String
    let unit: String
    let value: Double
    let date: Date
}

@MainActor
final class ExerciseStore: ObservableObject {
    @Published private(set) var exercises: [Exercise] = []

    private let storageKey = "personalbest.exercise.storage"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        load()
    }

    var activeExercises: [Exercise] {
        exercises.filter { $0.isArchived == false }
    }

    var archivedExercises: [Exercise] {
        exercises.filter(\.isArchived)
    }

    func addExercise(_ exercise: Exercise) {
        exercises.append(exercise)
        save()
    }

    func addExercisesFromTemplates(_ templates: [ExerciseTemplate]) {
        for template in templates {
            exercises.append(template.makeExercise())
        }
        save()
    }

    func updateExercise(_ exercise: Exercise) {
        guard let idx = exercises.firstIndex(where: { $0.id == exercise.id }) else { return }
        var updated = exercise
        updated.normalizeCurrentRecord()
        exercises[idx] = updated
        save()
    }

    func deleteExercise(_ id: UUID) {
        exercises.removeAll { $0.id == id }
        save()
    }

    func duplicateExercise(_ id: UUID) {
        guard let source = exercise(id: id) else { return }
        let copy = Exercise(
            name: "\(source.name) (Copy)",
            unit: source.unit,
            category: source.category,
            iconName: source.iconName,
            goal: source.goal,
            periodicGoalValue: source.periodicGoalValue,
            periodicGoalDeadline: source.periodicGoalDeadline,
            note: source.note,
            isFavorite: source.isFavorite,
            isPinned: false,
            isArchived: false,
            records: [],
            createdAt: Date()
        )
        exercises.append(copy)
        save()
    }

    func toggleFavorite(_ id: UUID) {
        guard let idx = exercises.firstIndex(where: { $0.id == id }) else { return }
        exercises[idx].isFavorite.toggle()
        save()
    }

    func togglePin(_ id: UUID) {
        guard let idx = exercises.firstIndex(where: { $0.id == id }) else { return }
        exercises[idx].isPinned.toggle()
        save()
    }

    func setArchived(_ id: UUID, archived: Bool) {
        guard let idx = exercises.firstIndex(where: { $0.id == id }) else { return }
        exercises[idx].isArchived = archived
        if archived { exercises[idx].isPinned = false }
        save()
    }

    @discardableResult
    func addRecord(exerciseID: UUID, record: Record) -> AddRecordResult {
        guard let idx = exercises.firstIndex(where: { $0.id == exerciseID }) else {
            return AddRecordResult(isNewPR: false, reachedGoal: false, reachedPeriodicGoal: false)
        }

        let previousBest = exercises[idx].currentRecordValue
        exercises[idx].records.append(record)
        exercises[idx].records.sort { $0.date < $1.date }
        exercises[idx].normalizeCurrentRecord()
        save()

        let isNewPR = record.value > previousBest
        let reachedGoal = (exercises[idx].goal ?? .greatestFiniteMagnitude) <= exercises[idx].currentRecordValue
        let reachedPeriodicGoal: Bool = {
            guard let target = exercises[idx].periodicGoalValue else { return false }
            return exercises[idx].currentRecordValue >= target
        }()

        return AddRecordResult(isNewPR: isNewPR, reachedGoal: reachedGoal, reachedPeriodicGoal: reachedPeriodicGoal)
    }

    func updateRecord(exerciseID: UUID, record: Record) {
        guard let exIndex = exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
        guard let recordIndex = exercises[exIndex].records.firstIndex(where: { $0.id == record.id }) else { return }
        exercises[exIndex].records[recordIndex] = record
        exercises[exIndex].records.sort { $0.date < $1.date }
        exercises[exIndex].normalizeCurrentRecord()
        save()
    }

    func deleteRecord(exerciseID: UUID, recordID: UUID) {
        guard let idx = exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
        exercises[idx].records.removeAll { $0.id == recordID }
        exercises[idx].normalizeCurrentRecord()
        save()
    }

    func exercise(id: UUID) -> Exercise? {
        exercises.first(where: { $0.id == id })
    }

    func allTags() -> [String] {
        Array(Set(exercises.flatMap { $0.records.flatMap(\.tags) })).sorted()
    }

    func exportJSONString() -> String? {
        let payload = ExportPayload(exercises: exercises)
        guard let data = try? encoder.encode(payload) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func exportData() throws -> Data {
        let payload = ExportPayload(exercises: exercises)
        return try encoder.encode(payload)
    }

    @discardableResult
    func importData(_ data: Data) throws -> Int {
        let payload = try decoder.decode(ExportPayload.self, from: data)
        var importedCount = 0
        for var candidate in payload.exercises {
            candidate.normalizeCurrentRecord()
            guard exercises.contains(where: { $0.id == candidate.id }) == false else { continue }
            exercises.append(candidate)
            importedCount += 1
        }
        save()
        return importedCount
    }

    func replaceAll(with exercises: [Exercise]) {
        self.exercises = exercises
        save()
    }

    func resetAll() {
        exercises.removeAll()
        save()
    }

    func allRecordsWithExercise() -> [GlobalRecordItem] {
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
        }
        .sorted { $0.date > $1.date }
    }

    private func save() {
        guard let data = try? encoder.encode(exercises) else { return }
        defaults.set(data, forKey: storageKey)
    }

    private func load() {
        guard let data = defaults.data(forKey: storageKey) else {
            exercises = []
            return
        }
        guard let decoded = try? decoder.decode([Exercise].self, from: data) else {
            exercises = []
            return
        }
        exercises = decoded.map {
            var exercise = $0
            exercise.normalizeCurrentRecord()
            return exercise
        }
    }
}
