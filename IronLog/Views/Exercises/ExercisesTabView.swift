import SwiftUI
import SwiftData

struct ExercisesTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Exercise.name) private var exercises: [Exercise]

    let weightUnit: WeightUnit

    @State private var searchText = ""
    @State private var selectedFilter: ExerciseFilter = .all
    @State private var isShowingAddExercise = false

    enum ExerciseFilter: Hashable {
        case all
        case favorites
        case muscleGroup(MuscleGroup)

        var label: String {
            switch self {
            case .all: return "All"
            case .favorites: return "Favorites"
            case .muscleGroup(let group): return group.displayName
            }
        }
    }

    private var filteredExercises: [Exercise] {
        exercises.filter { exercise in
            let matchesFilter: Bool
            switch selectedFilter {
            case .all:
                matchesFilter = true
            case .favorites:
                matchesFilter = exercise.isFavorite
            case .muscleGroup(let group):
                matchesFilter = exercise.muscleGroup == group
            }

            guard matchesFilter else { return false }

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
                filterBar

                if filteredExercises.isEmpty {
                    ContentUnavailableView(
                        "No Exercises Found",
                        systemImage: "dumbbell",
                        description: Text("Try another filter or tap + to add a custom exercise.")
                    )
                    .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filteredExercises) { exercise in
                            NavigationLink {
                                ExerciseDetailView(exercise: exercise, weightUnit: weightUnit)
                            } label: {
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(exercise.name)
                                            .font(.body.weight(.medium))
                                        HStack(spacing: 6) {
                                            MuscleGroupTag(muscleGroup: exercise.muscleGroup)
                                            Text(exercise.equipment)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    Button {
                                        exercise.isFavorite.toggle()
                                        try? modelContext.save()
                                    } label: {
                                        Image(systemName: exercise.isFavorite ? "star.fill" : "star")
                                            .foregroundStyle(exercise.isFavorite ? .yellow : .secondary)
                                    }
                                    .buttonStyle(.borderless)
                                    .accessibilityLabel(exercise.isFavorite ? "Remove from favorites" : "Add to favorites")
                                }
                                .padding(.vertical, 2)
                            }
                        }
                        .onDelete(perform: deleteExercises)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Exercises")
            .searchable(text: $searchText, prompt: "Search exercises")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingAddExercise = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("New exercise")
                }
            }
            .sheet(isPresented: $isShowingAddExercise) {
                AddExerciseView()
            }
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(.all)
                filterChip(.favorites)
                ForEach(MuscleGroup.allCases) { group in
                    filterChip(.muscleGroup(group))
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    private func filterChip(_ filter: ExerciseFilter) -> some View {
        let isSelected = selectedFilter == filter
        return Button {
            selectedFilter = filter
        } label: {
            Text(filter.label)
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

    private func deleteExercises(at offsets: IndexSet) {
        for index in offsets {
            let exercise = filteredExercises[index]
            if exercise.isCustom {
                modelContext.delete(exercise)
            }
        }
        try? modelContext.save()
    }
}

#Preview {
    ExercisesTabView(weightUnit: .pounds)
        .modelContainer(SeedData.makePreviewContainer())
}
