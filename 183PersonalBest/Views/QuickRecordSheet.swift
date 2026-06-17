import SwiftUI

struct QuickRecordSheet: View {
    @Environment(\.dismiss) private var dismiss

    let exercise: Exercise
    let onSave: (Record) -> AddRecordResult

    @State private var valueText = ""
    @State private var showTypoWarning = false
    @State private var pendingRecord: Record?

    var body: some View {
        NavigationStack {
            ZStack {
                AppScreenBackground()

                VStack(spacing: 24) {
                    HStack(spacing: 16) {
                        ExerciseIconBadge(iconName: exercise.iconName, size: 56)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(exercise.name)
                                .font(.title3.bold())
                                .foregroundStyle(AppColors.text)
                            Text("Current best")
                                .font(.caption)
                                .foregroundStyle(AppColors.secondary)
                            Text("\(exercise.currentRecordValue.asRecordString()) \(exercise.unit)")
                                .font(.title2.bold())
                                .foregroundStyle(AppColors.accent)
                        }
                        Spacer()
                    }
                    .padding(16)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))

                    VStack(spacing: 8) {
                        Text("New value")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppColors.secondary)

                        TextField("0", text: $valueText)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundStyle(AppColors.accent)
                            .multilineTextAlignment(.center)

                        Text(exercise.unit)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(AppColors.secondary)
                    }
                    .padding(.vertical, 20)

                    Spacer()

                    AccentButton("Save Record", icon: "bolt.fill") { attemptSave() }
                        .frame(maxWidth: .infinity)
                        .opacity(validValue == nil ? 0.5 : 1)
                        .disabled(validValue == nil)
                }
                .padding(20)
            }
            .navigationTitle("Quick Record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(AppColors.secondary)
                }
            }
            .alert("Unusual value", isPresented: $showTypoWarning) {
                Button("Save anyway") {
                    if let record = pendingRecord { finalizeSave(record) }
                }
                Button("Cancel", role: .cancel) { pendingRecord = nil }
            } message: {
                Text("This value is much lower than your current best. Check for a typo.")
            }
        }
    }

    private var validValue: Double? {
        guard let value = Double(valueText.replacingOccurrences(of: ",", with: ".")), value >= 0 else { return nil }
        return value
    }

    private func attemptSave() {
        guard let value = validValue else { return }
        let record = Record(value: value, date: Date(), tags: ["Training"])
        if exercise.currentRecordValue > 0 && value < exercise.currentRecordValue * 0.5 {
            pendingRecord = record
            showTypoWarning = true
            HapticService.warning()
            return
        }
        finalizeSave(record)
    }

    private func finalizeSave(_ record: Record) {
        let result = onSave(record)
        if result.isNewPR { HapticService.success() }
        dismiss()
    }
}
