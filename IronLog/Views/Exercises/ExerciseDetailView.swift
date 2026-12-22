import SwiftUI
import SwiftData

struct ExerciseDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<Workout> { $0.completedAt != nil },
        sort: \Workout.completedAt,
        order: .reverse
    ) private var completedWorkouts: [Workout]

    @Bindable var exercise: Exercise
    let weightUnit: WeightUnit

    private var sessionHistory: [(workout: Workout, entry: WorkoutExercise)] {
        completedWorkouts.compactMap { workout in
            guard let entry = workout.sortedEntries.first(where: {
                $0.exercise?.id == exercise.id
                    || $0.displayName.caseInsensitiveCompare(exercise.name) == .orderedSame
            }) else { return nil }
            let completed = entry.sortedSets.filter(\.isCompleted)
            return completed.isEmpty ? nil : (workout, entry)
        }
    }

    private var bestSetAllTime: WorkoutSet? {
        sessionHistory
            .compactMap { $0.entry.bestSet(in: weightUnit) }
            .max { $0.estimated1RM(in: weightUnit) < $1.estimated1RM(in: weightUnit) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        MuscleGroupTag(muscleGroup: exercise.muscleGroup)
                        Text(exercise.equipment)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button {
                            exercise.isFavorite.toggle()
                            try? modelContext.save()
                        } label: {
                            Image(systemName: exercise.isFavorite ? "star.fill" : "star")
                                .font(.title3)
                                .foregroundStyle(exercise.isFavorite ? .yellow : .secondary)
                        }
                        .buttonStyle(.plain)
                    }

                    TextField("Add form cues or equipment notes…", text: $exercise.notes, axis: .vertical)
                        .font(.subheadline)
                        .padding(10)
                        .background(IronTheme.subtleFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .lineLimit(2...5)
                }
                .padding(14)
                .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                HStack(spacing: 10) {
                    MetricCard(
                        title: "Sessions",
                        value: "\(sessionHistory.count)",
                        systemImage: "calendar",
                        tint: .blue
                    )
                    MetricCard(
                        title: "Best Set",
                        value: bestSetAllTime.map {
                            "\(WeightUnit.format($0.weight(in: weightUnit)))×\($0.reps)"
                        } ?? "—",
                        systemImage: "trophy.fill",
                        tint: .orange
                    )
                    MetricCard(
                        title: "Est. 1RM",
                        value: bestSetAllTime.map {
                            "\(WeightUnit.format($0.estimated1RM(in: weightUnit))) \(weightUnit.rawValue)"
                        } ?? "—",
                        systemImage: "chart.line.uptrend.xyaxis",
                        tint: .green
                    )
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("History")
                        .font(.headline)

                    if sessionHistory.isEmpty {
                        Text("Log this exercise in a workout to see your past sets and estimated 1RM here.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    } else {
                        ForEach(sessionHistory, id: \.entry.id) { item in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(item.workout.title)
                                        .font(.subheadline.weight(.semibold))
                                    Spacer()
                                    if let date = item.workout.completedAt {
                                        Text(Formatters.dayShort(date))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                ForEach(item.entry.sortedSets.filter(\.isCompleted)) { set in
                                    HStack {
                                        Text(set.setType.badgeLabel ?? "\(item.entry.workingSetNumber(for: set))")
                                            .font(.caption2.weight(.bold).monospacedDigit())
                                            .frame(width: 22, height: 22)
                                            .background(IronTheme.subtleFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                                        Text(Formatters.setSummary(
                                            weight: set.weight(in: weightUnit),
                                            reps: set.reps,
                                            unit: weightUnit
                                        ))
                                        .font(.subheadline.monospacedDigit())
                                        Spacer()
                                    }
                                }
                            }
                            .padding(14)
                            .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                }
            }
            .padding()
        }
        .background(IronTheme.groupedBackground)
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.large)
        .onDisappear {
            try? modelContext.save()
        }
    }
}
