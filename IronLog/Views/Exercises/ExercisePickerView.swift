import SwiftUI
import SwiftData

struct ExercisePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Exercise.name) private var exercises: [Exercise]

    let onSelect: ([Exercise]) -> Void

    @State private var searchText = ""
    @State private var selectedGroup: MuscleGroup?
    @State private var selectedIDs: Set<UUID> = []
    @State private var isShowingAddExercise = false

    private var filteredExercises: [Exercise] {
        exercises.filter { exercise in
            if let selectedGroup, exercise.muscleGroup != selectedGroup {
                return false
            }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }
            return exercise.name.localizedCaseInsensitiveContains(query)
                || exercise.equipment.localizedCaseInsensitiveContains(query)
                || exercise.muscleGroup.displayName.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        muscleChip(title: "All", isSelected: selectedGroup == nil) {
                            selectedGroup = nil
                        }
                        ForEach(MuscleGroup.allCases) { group in
                            muscleChip(title: group.displayName, isSelected: selectedGroup == group) {
                                selectedGroup = group
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }

                List {
                    ForEach(filteredExercises) { exercise in
                        let isSelected = selectedIDs.contains(exercise.id)
                        Button {
                            if isSelected {
                                selectedIDs.remove(exercise.id)
                            } else {
                                selectedIDs.insert(exercise.id)
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(isSelected ? IronTheme.accent : .secondary)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(exercise.name)
                                        .font(.body.weight(.medium))
                                        .foregroundStyle(.primary)
                                    HStack(spacing: 6) {
                                        MuscleGroupTag(muscleGroup: exercise.muscleGroup)
                                        Text(exercise.equipment)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer()

                                if exercise.isFavorite {
                                    Image(systemName: "star.fill")
                                        .font(.caption)
                                        .foregroundStyle(.yellow)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search exercises")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 12) {
                        Button {
                            isShowingAddExercise = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("Create custom exercise")

                        Button(selectedIDs.isEmpty ? "Add" : "Add (\(selectedIDs.count))") {
                            let orderedSelection = exercises.filter { selectedIDs.contains($0.id) }
                            onSelect(orderedSelection)
                            dismiss()
                        }
                        .fontWeight(.bold)
                        .disabled(selectedIDs.isEmpty)
                    }
                }
            }
            .sheet(isPresented: $isShowingAddExercise) {
                AddExerciseView { created in
                    selectedIDs.insert(created.id)
                }
            }
        }
    }

    private func muscleChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    isSelected ? IronTheme.accent : IronTheme.subtleFill,
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
    }
}
