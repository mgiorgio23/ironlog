import Foundation
import SwiftData

/// Future hook for syncing completed workouts to Apple HealthKit
/// once the HealthKit capability is enabled in Xcode.
protocol WorkoutHealthExporting: Sendable {
    func export(_ workout: Workout) async throws
}

@MainActor
enum WorkoutService {
    /// Returns sets from the most recent completed workout containing this exercise.
    static func previousSets(
        for exerciseName: String,
        exerciseID: UUID?,
        excluding workoutID: UUID?,
        completedWorkouts: [Workout]
    ) -> [WorkoutSet] {
        for workout in completedWorkouts {
            guard workout.completedAt != nil, workout.id != workoutID else { continue }
            if let entry = workout.sortedEntries.first(where: { entry in
                if let exerciseID, let entryExerciseID = entry.exercise?.id {
                    return entryExerciseID == exerciseID
                }
                return entry.displayName.caseInsensitiveCompare(exerciseName) == .orderedSame
            }) {
                let completed = entry.sortedSets.filter(\.isCompleted)
                if !completed.isEmpty {
                    return completed
                }
            }
        }
        return []
    }

    /// Starts a brand-new empty workout.
    @discardableResult
    static func startEmptyWorkout(in context: ModelContext) -> Workout {
        let workout = Workout(title: Workout.defaultTitle(), startedAt: Date())
        context.insert(workout)
        try? context.save()
        return workout
    }

    /// Duplicates a previous workout's exercises and target sets into a new active session.
    @discardableResult
    static func repeatWorkout(_ source: Workout, defaultUnit: WeightUnit, in context: ModelContext) -> Workout {
        let newWorkout = Workout(title: source.title, startedAt: Date())
        context.insert(newWorkout)

        for (entryIndex, sourceEntry) in source.sortedEntries.enumerated() {
            let resolvedExercise = sourceEntry.exercise ?? findOrCreateExercise(
                name: sourceEntry.displayName,
                muscleGroup: sourceEntry.muscleGroup,
                in: context
            )
            let newEntry = WorkoutExercise(
                order: entryIndex,
                exercise: resolvedExercise,
                workout: newWorkout,
                notes: sourceEntry.notes
            )
            context.insert(newEntry)

            let sourceSets = sourceEntry.sortedSets
            if sourceSets.isEmpty {
                let blankSet = WorkoutSet(order: 0, weight: 0, unit: defaultUnit, reps: 0, workoutExercise: newEntry)
                context.insert(blankSet)
            } else {
                for (setIndex, sourceSet) in sourceSets.enumerated() {
                    let copiedSet = WorkoutSet(
                        order: setIndex,
                        weight: sourceSet.weight,
                        unit: sourceSet.unit,
                        reps: sourceSet.reps,
                        setType: sourceSet.setType,
                        isCompleted: false,
                        workoutExercise: newEntry
                    )
                    context.insert(copiedSet)
                }
            }
        }

        try? context.save()
        return newWorkout
    }

    /// Adds selected exercises to a workout, pre-populating sets from the user's previous session when available.
    static func addExercises(
        _ exercises: [Exercise],
        to workout: Workout,
        completedWorkouts: [Workout],
        defaultUnit: WeightUnit,
        in context: ModelContext
    ) {
        var nextOrder = (workout.sortedEntries.last?.order ?? -1) + 1

        for exercise in exercises {
            let entry = WorkoutExercise(order: nextOrder, exercise: exercise, workout: workout)
            context.insert(entry)
            nextOrder += 1

            let previous = previousSets(
                for: exercise.name,
                exerciseID: exercise.id,
                excluding: workout.id,
                completedWorkouts: completedWorkouts
            )

            if previous.isEmpty {
                let initialSet = WorkoutSet(
                    order: 0,
                    weight: 0,
                    unit: defaultUnit,
                    reps: 0,
                    setType: .working,
                    isCompleted: false,
                    workoutExercise: entry
                )
                context.insert(initialSet)
            } else {
                for (setIndex, prevSet) in previous.enumerated() {
                    let newSet = WorkoutSet(
                        order: setIndex,
                        weight: prevSet.weight,
                        unit: prevSet.unit,
                        reps: prevSet.reps,
                        setType: prevSet.setType,
                        isCompleted: false,
                        workoutExercise: entry
                    )
                    context.insert(newSet)
                }
            }
        }

        try? context.save()
    }

    /// Appends a new set to a workout exercise, copying the previous set's weight and reps.
    @discardableResult
    static func addSet(
        to entry: WorkoutExercise,
        defaultUnit: WeightUnit,
        in context: ModelContext
    ) -> WorkoutSet {
        let existing = entry.sortedSets
        let lastSet = existing.last
        let newSet = WorkoutSet(
            order: (lastSet?.order ?? -1) + 1,
            weight: lastSet?.weight ?? 0,
            unit: lastSet?.unit ?? defaultUnit,
            reps: lastSet?.reps ?? 0,
            setType: lastSet?.setType == .warmup ? .working : (lastSet?.setType ?? .working),
            isCompleted: false,
            workoutExercise: entry
        )
        context.insert(newSet)
        try? context.save()
        return newSet
    }

    /// Deletes a set and normalizes ordering on the remaining sets.
    static func deleteSet(_ set: WorkoutSet, from entry: WorkoutExercise, in context: ModelContext) {
        context.delete(set)
        let remaining = entry.sortedSets.filter { $0.id != set.id }
        for (index, item) in remaining.enumerated() {
            item.order = index
        }
        try? context.save()
    }

    /// Re-indexes workout exercise order after moving or deleting entries.
    static func normalizeEntryOrder(for workout: Workout, in context: ModelContext) {
        for (index, entry) in workout.sortedEntries.enumerated() {
            entry.order = index
        }
        try? context.save()
    }

    static func finishWorkout(
        _ workout: Workout,
        dropIncompleteSets: Bool,
        markIncompleteComplete: Bool,
        in context: ModelContext
    ) {
        let now = Date()
        for entry in workout.sortedEntries {
            var remainingCount = 0
            for set in entry.sortedSets {
                if !set.isCompleted {
                    if dropIncompleteSets {
                        context.delete(set)
                    } else if markIncompleteComplete {
                        set.isCompleted = true
                        set.completedAt = now
                        remainingCount += 1
                    } else {
                        remainingCount += 1
                    }
                } else {
                    remainingCount += 1
                }
            }
            if remainingCount == 0 {
                context.delete(entry)
            }
        }

        workout.completedAt = now
        try? context.save()
    }

    private static func findOrCreateExercise(
        name: String,
        muscleGroup: MuscleGroup,
        in context: ModelContext
    ) -> Exercise {
        let descriptor = FetchDescriptor<Exercise>()
        if let match = (try? context.fetch(descriptor))?.first(where: {
            $0.name.caseInsensitiveCompare(name) == .orderedSame
        }) {
            return match
        }
        let created = Exercise(name: name, muscleGroup: muscleGroup, isCustom: true)
        context.insert(created)
        return created
    }
}
