import SwiftUI

struct ExerciseTemplatesView: View {
    @Environment(\.dismiss) private var dismiss

    let onAdd: ([ExerciseTemplate]) -> Void

    @State private var selected = Set<UUID>()

    var body: some View {
        NavigationStack {
            ZStack {
                AppScreenBackground()

                ScrollView {
                    VStack(spacing: 12) {
                        Text("Select exercises to add instantly")
                            .font(.subheadline)
                            .foregroundStyle(AppColors.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        ForEach(ExerciseTemplate.all) { template in
                            Button {
                                toggle(template.id)
                                HapticService.lightImpact()
                            } label: {
                                TemplateCell(template: template, isSelected: selected.contains(template.id))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Templates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(AppColors.secondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add (\(selected.count))") {
                        onAdd(ExerciseTemplate.all.filter { selected.contains($0.id) })
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(AppColors.accent)
                    .disabled(selected.isEmpty)
                }
            }
        }
    }

    private func toggle(_ id: UUID) {
        if selected.contains(id) {
            selected.remove(id)
        } else {
            selected.insert(id)
        }
    }
}
