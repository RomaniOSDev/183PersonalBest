import SwiftUI

struct RecordFormView: View {
    enum Mode {
        case create
        case edit(Record)
    }

    @Environment(\.dismiss) private var dismiss

    let mode: Mode
    let lastRecord: Record?
    let currentBest: Double
    let onSave: (Record) -> Void

    @State private var valueText = ""
    @State private var date = Date()
    @State private var note = ""
    @State private var tagsText = ""
    @State private var showTypoWarning = false
    @State private var pendingRecord: Record?

    private let suggestedTags = ["Personal Best", "Competition", "Training", "Recovery"]

    init(
        mode: Mode,
        lastRecord: Record? = nil,
        currentBest: Double = 0,
        onSave: @escaping (Record) -> Void
    ) {
        self.mode = mode
        self.lastRecord = lastRecord
        self.currentBest = currentBest
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppScreenBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        if currentBest > 0 {
                            GlassCard(accentBorder: true) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Current best")
                                            .font(.caption)
                                            .foregroundStyle(AppColors.secondary)
                                        Text(currentBest.asRecordString())
                                            .font(.title.bold())
                                            .foregroundStyle(AppColors.accent)
                                    }
                                    Spacer()
                                    Image(systemName: "trophy.fill")
                                        .font(.title)
                                        .foregroundStyle(AppColors.accent.opacity(0.6))
                                }
                            }
                        }

                        FormSectionCard(title: "Value") {
                            TextField("Enter value", text: $valueText)
                                .keyboardType(.decimalPad)
                                .font(.title2.bold())
                                .foregroundStyle(AppColors.accent)
                                .multilineTextAlignment(.center)
                                .padding(.vertical, 8)

                            DatePicker("Date", selection: $date, displayedComponents: .date)

                            if let lastRecord {
                                Button {
                                    valueText = lastRecord.value.asRecordString()
                                    date = Date()
                                    note = lastRecord.note ?? ""
                                    tagsText = lastRecord.tags.joined(separator: ", ")
                                    HapticService.lightImpact()
                                } label: {
                                    HStack {
                                        Image(systemName: "arrow.counterclockwise")
                                        Text("Same as last (\(lastRecord.value.asRecordString()))")
                                    }
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AppColors.accent)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(AppColors.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        FormSectionCard(title: "Notes") {
                            TextEditor(text: $note)
                                .frame(minHeight: 80)
                                .scrollContentBackground(.hidden)
                        }

                        FormSectionCard(title: "Tags") {
                            TextField("Comma separated tags", text: $tagsText)
                                .foregroundStyle(AppColors.text)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(suggestedTags, id: \.self) { tag in
                                        FilterChip(tag, isSelected: parsedTags.contains(tag)) {
                                            appendTag(tag)
                                        }
                                    }
                                }
                            }
                        }

                        AccentButton("Save Record", icon: "checkmark") { attemptSave() }
                            .frame(maxWidth: .infinity)
                            .opacity(parsedValue == nil ? 0.5 : 1)
                            .disabled(parsedValue == nil)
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
            .alert("Unusual value", isPresented: $showTypoWarning) {
                Button("Save anyway") {
                    if let record = pendingRecord { finalizeSave(record) }
                }
                Button("Cancel", role: .cancel) { pendingRecord = nil }
            } message: {
                Text("This value is much lower than your current best. Check for a typo.")
            }
        }
        .onAppear(perform: fillForEditIfNeeded)
    }

    private var modeTitle: String {
        switch mode {
        case .create: return "New Record"
        case .edit: return "Edit Record"
        }
    }

    private var parsedValue: Double? {
        guard let value = Double(valueText.replacingOccurrences(of: ",", with: ".")), value >= 0 else { return nil }
        return value
    }

    private func appendTag(_ tag: String) {
        var existing = parsedTags
        if existing.contains(tag) {
            existing.removeAll { $0 == tag }
        } else {
            existing.append(tag)
        }
        tagsText = existing.joined(separator: ", ")
    }

    private var parsedTags: [String] {
        tagsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
    }

    private func fillForEditIfNeeded() {
        guard case .edit(let record) = mode else { return }
        valueText = record.value.asRecordString()
        date = record.date
        note = record.note ?? ""
        tagsText = record.tags.joined(separator: ", ")
    }

    private func attemptSave() {
        guard let value = parsedValue else { return }

        let record: Record
        switch mode {
        case .create:
            record = Record(value: value, date: date, note: note.isEmpty ? nil : note, tags: parsedTags)
        case .edit(let existing):
            record = Record(
                id: existing.id,
                value: value,
                date: date,
                note: note.isEmpty ? nil : note,
                tags: parsedTags,
                createdAt: existing.createdAt
            )
        }

        if currentBest > 0 && value < currentBest * 0.5 {
            pendingRecord = record
            showTypoWarning = true
            HapticService.warning()
            return
        }
        finalizeSave(record)
    }

    private func finalizeSave(_ record: Record) {
        onSave(record)
        dismiss()
    }
}
