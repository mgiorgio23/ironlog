import SwiftUI
import SwiftData

struct WorkoutDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var workout: Workout
    let weightUnit: WeightUnit
    let onRepeat: () -> Void

    @State private var isShowingDeleteConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("Workout Title", text: $workout.title)
                        .font(.title2.weight(.bold))

                    if let completedAt = workout.completedAt {
                        Text(Formatters.workoutDate(completedAt))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    TextField("Notes…", text: $workout.notes, axis: .vertical)
                        .font(.subheadline)
                        .padding(10)
                        .background(IronTheme.subtleFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .lineLimit(1...5)
                }
                .padding(14)
                .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                HStack(spacing: 10) {
                    MetricCard(
                        title: "Duration",
                        value: Formatters.shortDuration(workout.duration()),
                        systemImage: "clock.fill",
                        tint: .orange
                    )
                    MetricCard(
                        title: "Sets",
                        value: "\(workout.completedSetCount)",
                        systemImage: "checkmark.circle.fill",
                        tint: .green
                    )
                    MetricCard(
                        title: "Volume",
                        value: Formatters.compactVolume(workout.totalVolume(in: weightUnit), unit: weightUnit),
                        systemImage: "scalemass.fill",
                        tint: .blue
                    )
                }

                ForEach(workout.sortedEntries) { entry in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(entry.displayName)
                                    .font(.headline)
                                MuscleGroupTag(muscleGroup: entry.muscleGroup)
                            }
                            Spacer()
                            if let best = entry.bestSet(in: weightUnit) {
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("Est. 1RM")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                    Text("\(WeightUnit.format(best.estimated1RM(in: weightUnit))) \(weightUnit.rawValue)")
                                        .font(.caption.weight(.bold).monospacedDigit())
                                        .foregroundStyle(IronTheme.accent)
                                }
                            }
                        }

                        if !entry.notes.isEmpty {
                            Text(entry.notes)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        ForEach(entry.sortedSets) { set in
                            HStack(spacing: 12) {
                                Text(set.setType.badgeLabel ?? "\(entry.workingSetNumber(for: set))")
                                    .font(.caption.weight(.bold).monospacedDigit())
                                    .frame(width: 24, height: 24)
                                    .background(IronTheme.subtleFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))

                                Text(Formatters.setSummary(
                                    weight: set.weight(in: weightUnit),
                                    reps: set.reps,
                                    unit: weightUnit
                                ))
                                .font(.subheadline.monospacedDigit())

                                Spacer()

                                if set.isCompleted {
                                    Text("\(WeightUnit.format(set.volume(in: weightUnit))) \(weightUnit.rawValue)")
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                } else {
                                    Text("Skipped")
                                        .font(.caption2)
                                        .foregroundStyle(.tertiary)
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                Button {
                    onRepeat()
                } label: {
                    Label("Repeat This Workout", systemImage: "arrow.clockwise")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(IronTheme.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding()
        }
        .background(IronTheme.groupedBackground)
        .navigationTitle("Summary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    isShowingDeleteConfirm = true
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                }
                .accessibilityLabel("Delete workout")
            }
        }
        .onDisappear {
            try? modelContext.save()
        }
        .confirmationDialog("Delete this workout?", isPresented: $isShowingDeleteConfirm, titleVisibility: .visible) {
            Button("Delete Workout", role: .destructive) {
                modelContext.delete(workout)
                try? modelContext.save()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}
