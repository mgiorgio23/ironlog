import SwiftUI
import SwiftData

struct AddExerciseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var onCreated: ((Exercise) -> Void)?

    @State private var name = ""
    @State private var muscleGroup: MuscleGroup = .chest
    @State private var equipment = "Barbell"
    @State private var notes = ""

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Exercise Name", text: $name)
                        .textInputAutocapitalization(.words)

                    Picker("Muscle Group", selection: $muscleGroup) {
                        ForEach(MuscleGroup.allCases) { group in
                            Text(group.displayName).tag(group)
                        }
                    }

                    Picker("Equipment", selection: $equipment) {
                        ForEach(Exercise.equipmentOptions, id: \.self) { option in
                            Text(option).tag(option)
                        }
                    }
                }

                Section("Notes (Optional)") {
                    TextField("Form cues, machine settings…", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let exercise = Exercise(
                            name: trimmedName,
                            muscleGroup: muscleGroup,
                            equipment: equipment,
                            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
                            isCustom: true
                        )
                        modelContext.insert(exercise)
                        try? modelContext.save()
                        onCreated?(exercise)
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .disabled(trimmedName.isEmpty)
                }
            }
        }
    }
}
