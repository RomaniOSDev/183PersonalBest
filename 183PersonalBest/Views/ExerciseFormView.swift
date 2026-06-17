import SwiftUI

struct ExerciseFormView: View {
    enum Mode {
        case create
        case edit(Exercise)
    }

    @Environment(\.dismiss) private var dismiss

    let mode: Mode
    let onSave: (Exercise) -> Void

    @State private var name = ""
    @State private var unit = "kg"
    @State private var selectedUnitPreset: UnitPreset = .kg
    @State private var useCustomUnit = false
    @State private var category: Category = .strength
    @State private var iconName = "dumbbell.fill"
    @State private var goalText = ""
    @State private var periodicGoalText = ""
    @State private var periodicGoalDeadline = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    @State private var hasPeriodicGoal = false
    @State private var note = ""
    @State private var isFavorite = false

    private let iconOptions = [
        "dumbbell.fill", "figure.run", "figure.cooldown", "bicycle", "flame.fill",
        "bolt.heart.fill", "🏋️", "🏃", "🚴", "⏱️"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppScreenBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        FormSectionCard(title: "Main") {
                            TextField("Exercise name", text: $name)
                                .foregroundStyle(AppColors.text)

                            Toggle("Custom unit", isOn: $useCustomUnit)
                                .tint(AppColors.accent)

                            if useCustomUnit {
                                TextField("Unit", text: $unit)
                                    .foregroundStyle(AppColors.text)
                            } else {
                                Picker("Unit", selection: $selectedUnitPreset) {
                                    ForEach(UnitPreset.allCases) { preset in
                                        Text(preset.title).tag(preset)
                                    }
                                }
                                .onChange(of: selectedUnitPreset) { unit = $0.rawValue }
                            }

                            Picker("Category", selection: $category) {
                                ForEach(Category.allCases) { item in
                                    Text(item.title).tag(item)
                                }
                            }
                        }

                        FormSectionCard(title: "Icon") {
                            IconPickerGrid(icons: iconOptions, selected: $iconName)
                        }

                        FormSectionCard(title: "Goals") {
                            TextField("Lifetime goal value", text: $goalText)
                                .keyboardType(.decimalPad)
                                .foregroundStyle(AppColors.text)

                            Toggle("Periodic goal", isOn: $hasPeriodicGoal)
                                .tint(AppColors.accent)

                            if hasPeriodicGoal {
                                TextField("Target value", text: $periodicGoalText)
                                    .keyboardType(.decimalPad)
                                    .foregroundStyle(AppColors.text)
                                DatePicker("Deadline", selection: $periodicGoalDeadline, displayedComponents: .date)
                            }
                        }

                        FormSectionCard(title: "Optional") {
                            TextEditor(text: $note)
                                .frame(minHeight: 90)
                                .scrollContentBackground(.hidden)
                            Toggle("Add to favorites", isOn: $isFavorite)
                                .tint(AppColors.accent)
                        }

                        AccentButton("Save Exercise", icon: "checkmark") { save() }
                            .frame(maxWidth: .infinity)
                            .opacity(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
                            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(16)
                }
            }
            .navigationTitle(modeTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(AppColors.secondary)
                }
            }
        }
        .onAppear(perform: fillForEditIfNeeded)
    }

    private var modeTitle: String {
        switch mode {
        case .create: return "New Exercise"
        case .edit: return "Edit Exercise"
        }
    }

    private func fillForEditIfNeeded() {
        guard case .edit(let exercise) = mode else { return }
        name = exercise.name
        unit = exercise.unit
        if let preset = UnitPreset(rawValue: exercise.unit) {
            selectedUnitPreset = preset
            useCustomUnit = false
        } else {
            useCustomUnit = true
        }
        category = exercise.category
        iconName = exercise.iconName
        goalText = exercise.goal?.asRecordString() ?? ""
        if let periodic = exercise.periodicGoalValue {
            hasPeriodicGoal = true
            periodicGoalText = periodic.asRecordString()
            periodicGoalDeadline = exercise.periodicGoalDeadline ?? Date()
        }
        note = exercise.note ?? ""
        isFavorite = exercise.isFavorite
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedUnit = (useCustomUnit ? unit : selectedUnitPreset.rawValue)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let parsedGoal = Double(goalText.replacingOccurrences(of: ",", with: "."))
        let parsedPeriodic = hasPeriodicGoal ? Double(periodicGoalText.replacingOccurrences(of: ",", with: ".")) : nil

        switch mode {
        case .create:
            onSave(Exercise(
                name: trimmedName,
                unit: trimmedUnit.isEmpty ? "reps" : trimmedUnit,
                category: category,
                iconName: iconName,
                goal: parsedGoal,
                periodicGoalValue: parsedPeriodic,
                periodicGoalDeadline: hasPeriodicGoal ? periodicGoalDeadline : nil,
                note: note.isEmpty ? nil : note,
                isFavorite: isFavorite
            ))
        case .edit(let existing):
            var updated = existing
            updated.name = trimmedName
            updated.unit = trimmedUnit.isEmpty ? "reps" : trimmedUnit
            updated.category = category
            updated.iconName = iconName
            updated.goal = parsedGoal
            updated.periodicGoalValue = parsedPeriodic
            updated.periodicGoalDeadline = hasPeriodicGoal ? periodicGoalDeadline : nil
            updated.note = note.isEmpty ? nil : note
            updated.isFavorite = isFavorite
            onSave(updated)
        }
        dismiss()
    }
}
