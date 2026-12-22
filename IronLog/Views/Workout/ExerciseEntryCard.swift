import SwiftUI
import SwiftData

struct ExerciseEntryCard: View {
    @Environment(\.modelContext) private var modelContext

    @Bindable var entry: WorkoutExercise
    let previousSets: [WorkoutSet]
    let weightUnit: WeightUnit
    let canMoveUp: Bool
    let canMoveDown: Bool
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let onRemove: () -> Void

    @State private var isShowingNotes = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(entry.displayName)
                        .font(.headline)
                        .foregroundStyle(IronTheme.accent)
                    MuscleGroupTag(muscleGroup: entry.muscleGroup)
                }

                Spacer()

                Menu {
                    Button {
                        isShowingNotes = true
                    } label: {
                        Label(entry.notes.isEmpty ? "Add Note" : "Edit Note", systemImage: "note.text")
                    }

                    if canMoveUp {
                        Button(action: onMoveUp) {
                            Label("Move Up", systemImage: "arrow.up")
                        }
                    }

                    if canMoveDown {
                        Button(action: onMoveDown) {
                            Label("Move Down", systemImage: "arrow.down")
                        }
                    }

                    Divider()

                    Button(role: .destructive, action: onRemove) {
                        Label("Remove Exercise", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .padding(4)
                }
            }

            if isShowingNotes || !entry.notes.isEmpty {
                TextField("Exercise note (grip, seat height, cues)…", text: $entry.notes, axis: .vertical)
                    .font(.caption)
                    .padding(8)
                    .background(IronTheme.subtleFill, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .lineLimit(1...4)
            }

            // Column headers
            HStack(spacing: 8) {
                Text("SET")
                    .frame(width: 34, alignment: .center)
                Text("PREV")
                    .frame(maxWidth: .infinity, alignment: .center)
                Text(weightUnit.shortLabel)
                    .frame(width: 72, alignment: .center)
                Text("REPS")
                    .frame(width: 58, alignment: .center)
                Image(systemName: "checkmark")
                    .frame(width: 36, alignment: .center)
            }
            .font(.caption2.weight(.bold))
            .foregroundStyle(.secondary)
            .padding(.top, 2)

            ForEach(Array(entry.sortedSets.enumerated()), id: \.element.id) { index, set in
                let prev = previousSets.indices.contains(index) ? previousSets[index] : nil
                SetRowView(
                    set: set,
                    workingNumber: entry.workingSetNumber(for: set),
                    previousSet: prev,
                    weightUnit: weightUnit,
                    onDelete: {
                        WorkoutService.deleteSet(set, from: entry, in: modelContext)
                    }
                )
            }

            Button {
                WorkoutService.addSet(to: entry, defaultUnit: weightUnit, in: modelContext)
            } label: {
                Label("Add Set", systemImage: "plus")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(IronTheme.subtleFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
        }
        .padding(14)
        .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct SetRowView: View {
    @Environment(\.modelContext) private var modelContext

    @Bindable var set: WorkoutSet
    let workingNumber: Int
    let previousSet: WorkoutSet?
    let weightUnit: WeightUnit
    let onDelete: () -> Void

    @State private var weightText: String = ""
    @State private var repsText: String = ""
    @State private var hapticCounter: Int = 0
    @FocusState private var focusedField: Field?

    enum Field {
        case weight
        case reps
    }

    var body: some View {
        HStack(spacing: 8) {
            SetTypeBadge(setType: set.setType, workingNumber: workingNumber) { newType in
                set.setType = newType
                try? modelContext.save()
            }
            .frame(width: 34)

            Group {
                if let previousSet {
                    let prevWeight = previousSet.weight(in: weightUnit)
                    Text(Formatters.previousHint(weight: prevWeight, reps: previousSet.reps))
                        .foregroundStyle(.secondary)
                        .onTapGesture {
                            applyPrevious(previousSet)
                        }
                } else {
                    Text("—")
                        .foregroundStyle(.tertiary)
                }
            }
            .font(.caption.monospacedDigit())
            .frame(maxWidth: .infinity, alignment: .center)

            TextField("0", text: $weightText)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .focused($focusedField, equals: .weight)
                .padding(.vertical, 7)
                .frame(width: 72)
                .background(inputBackground, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .onChange(of: weightText) { _, newValue in
                    commitWeight(newValue)
                }

            TextField("0", text: $repsText)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .focused($focusedField, equals: .reps)
                .padding(.vertical, 7)
                .frame(width: 58)
                .background(inputBackground, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .onChange(of: repsText) { _, newValue in
                    commitReps(newValue)
                }

            Button {
                toggleComplete()
            } label: {
                Image(systemName: set.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(set.isCompleted ? IronTheme.success : .secondary)
                    .frame(width: 36, height: 34)
            }
            .buttonStyle(.plain)
            .sensoryFeedback(.success, trigger: hapticCounter)
            .accessibilityLabel(set.isCompleted ? "Mark set incomplete" : "Complete set")
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 4)
        .background(
            set.isCompleted ? IronTheme.success.opacity(0.11) : Color.clear,
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .contextMenu {
            if let previousSet {
                Button {
                    applyPrevious(previousSet)
                } label: {
                    Label("Copy Previous", systemImage: "arrow.uturn.backward")
                }
            }
            Button(role: .destructive, action: onDelete) {
                Label("Delete Set", systemImage: "trash")
            }
        }
        .onAppear {
            syncFieldsFromModel()
        }
        .onChange(of: weightUnit) { _, _ in
            if focusedField == nil {
                syncFieldsFromModel()
            }
        }
    }

    private var inputBackground: Color {
        set.isCompleted ? IronTheme.success.opacity(0.16) : IronTheme.subtleFill
    }

    private func syncFieldsFromModel() {
        let converted = set.weight(in: weightUnit)
        weightText = converted > 0 ? WeightUnit.format(converted) : ""
        repsText = set.reps > 0 ? "\(set.reps)" : ""
    }

    private func commitWeight(_ raw: String) {
        let normalized = raw.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        if normalized.isEmpty {
            set.setWeight(0, in: weightUnit)
            return
        }
        if let value = Double(normalized), value >= 0 {
            set.setWeight(value, in: weightUnit)
        }
    }

    private func commitReps(_ raw: String) {
        let digitsOnly = raw.filter(\.isNumber)
        if digitsOnly != raw {
            repsText = digitsOnly
        }
        if digitsOnly.isEmpty {
            set.reps = 0
            return
        }
        if let value = Int(digitsOnly), value >= 0 {
            set.reps = value
        }
    }

    private func applyPrevious(_ prev: WorkoutSet) {
        let converted = prev.weight(in: weightUnit)
        set.setWeight(converted, in: weightUnit)
        set.reps = prev.reps
        syncFieldsFromModel()
        try? modelContext.save()
    }

    private func toggleComplete() {
        if !set.isCompleted {
            // Auto-fill from previous session if the user taps check with blank inputs.
            if set.weight == 0 && set.reps == 0, let previousSet {
                applyPrevious(previousSet)
            }
            set.isCompleted = true
            set.completedAt = Date()
            hapticCounter += 1
        } else {
            set.isCompleted = false
            set.completedAt = nil
        }
        focusedField = nil
        try? modelContext.save()
    }
}
