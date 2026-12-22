import SwiftUI
import SwiftData

struct HistoryTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<Workout> { $0.completedAt != nil },
        sort: \Workout.completedAt,
        order: .reverse
    ) private var completedWorkouts: [Workout]

    let weightUnit: WeightUnit
    let onRepeatWorkout: (Workout) -> Void

    @State private var searchText = ""

    private var filteredWorkouts: [Workout] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return completedWorkouts }
        return completedWorkouts.filter { workout in
            if workout.title.localizedCaseInsensitiveContains(query) {
                return true
            }
            return workout.sortedEntries.contains {
                $0.displayName.localizedCaseInsensitiveContains(query)
            }
        }
    }

    private var groupedWorkouts: [(key: String, date: Date, workouts: [Workout])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredWorkouts) { workout -> Date in
            let ref = workout.completedAt ?? workout.startedAt
            let comps = calendar.dateComponents([.year, .month], from: ref)
            return calendar.date(from: comps) ?? ref
        }
        return grouped
            .map { (key: Formatters.monthSectionTitle($0.key), date: $0.key, workouts: $0.value) }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            Group {
                if completedWorkouts.isEmpty {
                    ContentUnavailableView(
                        "No Workout History",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("Finished workouts will show up here with sets, reps, duration, and total volume.")
                    )
                } else if filteredWorkouts.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
                    List {
                        ForEach(groupedWorkouts, id: \.date) { section in
                            Section(section.key) {
                                ForEach(section.workouts) { workout in
                                    NavigationLink {
                                        WorkoutDetailView(
                                            workout: workout,
                                            weightUnit: weightUnit,
                                            onRepeat: { onRepeatWorkout(workout) }
                                        )
                                    } label: {
                                        HistoryRow(workout: workout, weightUnit: weightUnit)
                                    }
                                }
                                .onDelete { offsets in
                                    deleteWorkouts(at: offsets, in: section.workouts)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("History")
            .searchable(text: $searchText, prompt: "Search workouts or exercises")
        }
    }

    private func deleteWorkouts(at offsets: IndexSet, in sectionWorkouts: [Workout]) {
        for index in offsets {
            modelContext.delete(sectionWorkouts[index])
        }
        try? modelContext.save()
    }
}

private struct HistoryRow: View {
    let workout: Workout
    let weightUnit: WeightUnit

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(workout.title)
                    .font(.headline)
                Spacer()
                if let completedAt = workout.completedAt {
                    Text(Formatters.dayShort(completedAt))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 14) {
                Label(Formatters.shortDuration(workout.duration()), systemImage: "clock")
                Label("\(workout.completedSetCount) sets", systemImage: "checkmark.circle")
                Label(Formatters.compactVolume(workout.totalVolume(in: weightUnit), unit: weightUnit), systemImage: "scalemass")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            let summary = workout.sortedEntries
                .prefix(4)
                .map { "\($0.completedSetCount)× \($0.displayName)" }
                .joined(separator: " • ")

            if !summary.isEmpty {
                Text(summary)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    HistoryTabView(weightUnit: .pounds, onRepeatWorkout: { _ in })
        .modelContainer(SeedData.makePreviewContainer())
}
