import SwiftUI
import SwiftData
import UIKit

struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(
        filter: #Predicate<Workout> { $0.completedAt != nil },
        sort: \Workout.completedAt,
        order: .reverse
    ) private var completedWorkouts: [Workout]

    @Bindable var workout: Workout
    let weightUnit: WeightUnit
    let onFinish: (CompletedWorkoutSummary) -> Void
    let onDiscard: () -> Void

    @State private var isShowingExercisePicker = false
    @State private var isShowingDiscardConfirm = false
    @State private var isShowingFinishOptions = false
    @State private var isEditingNotes = false
    @FocusState private var isInputFocused: Bool

    private var incompleteSetCount: Int {
        workout.totalSetCount - workout.completedSetCount
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    headerCard

                    if workout.sortedEntries.isEmpty {
                        emptyExercisesState
                    } else {
                        ForEach(workout.sortedEntries) { entry in
                            let previous = WorkoutService.previousSets(
                                for: entry.displayName,
                                exerciseID: entry.exercise?.id,
                                excluding: workout.id,
                                completedWorkouts: completedWorkouts
                            )
                            ExerciseEntryCard(
                                entry: entry,
                                previousSets: previous,
                                weightUnit: weightUnit,
                                canMoveUp: entry.order > (workout.sortedEntries.first?.order ?? 0),
                                canMoveDown: entry.order < (workout.sortedEntries.last?.order ?? 0),
                                onMoveUp: { moveEntry(entry, direction: -1) },
                                onMoveDown: { moveEntry(entry, direction: 1) },
                                onRemove: { removeEntry(entry) }
                            )
                        }
                    }

                    Button {
                        isInputFocused = false
                        isShowingExercisePicker = true
                    } label: {
                        Label("Add Exercise", systemImage: "plus.circle.fill")
                            .font(.headline)
                            .foregroundStyle(IronTheme.accent)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(IronTheme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Button(role: .destructive) {
                        isShowingDiscardConfirm = true
                    } label: {
                        Text("Discard Workout")
                            .font(.subheadline.weight(.medium))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .padding(.top, 4)
                }
                .padding()
            }
            .background(IronTheme.groupedBackground)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Log Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.down")
                            .fontWeight(.semibold)
                    }
                    .accessibilityLabel("Minimize workout")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Finish") {
                        handleFinishTapped()
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(IronTheme.success)
                }

                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $isShowingExercisePicker) {
                ExercisePickerView { selectedExercises in
                    WorkoutService.addExercises(
                        selectedExercises,
                        to: workout,
                        completedWorkouts: completedWorkouts,
                        defaultUnit: weightUnit,
                        in: modelContext
                    )
                }
            }
            .confirmationDialog(
                "Discard this workout?",
                isPresented: $isShowingDiscardConfirm,
                titleVisibility: .visible
            ) {
                Button("Discard Workout", role: .destructive) {
                    modelContext.delete(workout)
                    try? modelContext.save()
                    onDiscard()
                }
                Button("Keep Logging", role: .cancel) {}
            } message: {
                Text("All sets logged in this session will be permanently deleted.")
            }
            .confirmationDialog(
                "You have \(incompleteSetCount) unchecked set\(incompleteSetCount == 1 ? "" : "s")",
                isPresented: $isShowingFinishOptions,
                titleVisibility: .visible
            ) {
                Button("Finish & Save Completed Only") {
                    completeWorkout(dropIncomplete: true, markAllComplete: false)
                }
                Button("Complete All & Finish") {
                    completeWorkout(dropIncomplete: false, markAllComplete: true)
                }
                Button("Keep Logging", role: .cancel) {}
            }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Workout Name", text: $workout.title)
                .font(.title2.weight(.bold))
                .focused($isInputFocused)
                .submitLabel(.done)

            TimelineView(.periodic(from: .now, by: 1)) { context in
                HStack(spacing: 16) {
                    Label(Formatters.elapsed(workout.duration(relativeTo: context.date)), systemImage: "timer")
                        .monospacedDigit()
                    Label("\(workout.completedSetCount) sets", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(workout.completedSetCount > 0 ? IronTheme.success : .secondary)
                    Label(Formatters.compactVolume(workout.totalVolume(in: weightUnit), unit: weightUnit), systemImage: "scalemass.fill")
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            }

            if isEditingNotes || !workout.notes.isEmpty {
                TextField("Workout notes…", text: $workout.notes, axis: .vertical)
                    .font(.subheadline)
                    .padding(10)
                    .background(IronTheme.subtleFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .lineLimit(2...5)
            } else {
                Button {
                    isEditingNotes = true
                } label: {
                    Label("Add workout note", systemImage: "note.text.badge.plus")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var emptyExercisesState: some View {
        VStack(spacing: 10) {
            Image(systemName: "dumbbell")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("Ready to lift")
                .font(.headline)
            Text("Add your first exercise below to start logging sets, reps, and weight.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 16)
        .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func handleFinishTapped() {
        if workout.sortedEntries.isEmpty || workout.totalSetCount == 0 {
            completeWorkout(dropIncomplete: true, markAllComplete: false)
            return
        }
        if incompleteSetCount > 0 {
            isShowingFinishOptions = true
        } else {
            completeWorkout(dropIncomplete: false, markAllComplete: false)
        }
    }

    private func completeWorkout(dropIncomplete: Bool, markAllComplete: Bool) {
        WorkoutService.finishWorkout(
            workout,
            dropIncompleteSets: dropIncomplete,
            markIncompleteComplete: markAllComplete,
            in: modelContext
        )
        let summary = CompletedWorkoutSummary(
            title: workout.title,
            duration: workout.duration(),
            exerciseCount: workout.sortedEntries.count,
            completedSets: workout.completedSetCount,
            totalVolume: workout.totalVolume(in: weightUnit)
        )
        onFinish(summary)
    }

    private func moveEntry(_ entry: WorkoutExercise, direction: Int) {
        var entries = workout.sortedEntries
        guard let currentIndex = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        let targetIndex = currentIndex + direction
        guard entries.indices.contains(targetIndex) else { return }
        entries.swapAt(currentIndex, targetIndex)
        for (index, item) in entries.enumerated() {
            item.order = index
        }
        try? modelContext.save()
    }

    private func removeEntry(_ entry: WorkoutExercise) {
        modelContext.delete(entry)
        try? modelContext.save()
        WorkoutService.normalizeEntryOrder(for: workout, in: modelContext)
    }
}
