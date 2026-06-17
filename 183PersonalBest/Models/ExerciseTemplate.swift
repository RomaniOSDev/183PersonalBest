import Foundation

struct ExerciseTemplate: Identifiable {
    let id = UUID()
    let name: String
    let unit: String
    let category: Category
    let iconName: String
    let goal: Double?

    static let all: [ExerciseTemplate] = [
        ExerciseTemplate(name: "Bench Press", unit: "kg", category: .strength, iconName: "dumbbell.fill", goal: 100),
        ExerciseTemplate(name: "Squat", unit: "kg", category: .strength, iconName: "dumbbell.fill", goal: 140),
        ExerciseTemplate(name: "Deadlift", unit: "kg", category: .strength, iconName: "dumbbell.fill", goal: 180),
        ExerciseTemplate(name: "Pull-ups", unit: "reps", category: .strength, iconName: "figure.strengthtraining.traditional", goal: 20),
        ExerciseTemplate(name: "5K Run", unit: "min", category: .running, iconName: "figure.run", goal: 25),
        ExerciseTemplate(name: "10K Run", unit: "min", category: .running, iconName: "figure.run", goal: 50),
        ExerciseTemplate(name: "Cycling", unit: "km", category: .cycling, iconName: "bicycle", goal: 50),
        ExerciseTemplate(name: "Plank", unit: "sec", category: .flexibility, iconName: "figure.cooldown", goal: 120),
        ExerciseTemplate(name: "Jump Rope", unit: "min", category: .cardio, iconName: "flame.fill", goal: 15),
        ExerciseTemplate(name: "Swimming", unit: "m", category: .cardio, iconName: "drop.fill", goal: 1000)
    ]

    func makeExercise() -> Exercise {
        Exercise(
            name: name,
            unit: unit,
            category: category,
            iconName: iconName,
            goal: goal
        )
    }
}

enum UnitPreset: String, CaseIterable, Identifiable {
    case kg, lbs, sec, min, reps, km, m

    var id: String { rawValue }
    var title: String { rawValue }
}
