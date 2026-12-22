import Foundation
import SwiftData

@Model
final class WorkoutExercise {
    var id: UUID = UUID()
    var order: Int = 0
    var notes: String = ""
    var exerciseNameSnapshot: String = ""
    var muscleGroupRawSnapshot: String = MuscleGroup.fullBody.rawValue

    var workout: Workout?
    var exercise: Exercise?

    @Relationship(deleteRule: .cascade, inverse: \WorkoutSet.workoutExercise)
    var sets: [WorkoutSet]? = []

    init(
        id: UUID = UUID(),
        order: Int,
        exercise: Exercise,
        workout: Workout? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.order = order
        self.exercise = exercise
        self.workout = workout
        self.notes = notes
        self.exerciseNameSnapshot = exercise.name
        self.muscleGroupRawSnapshot = exercise.muscleGroupRaw
    }

    var displayName: String {
        exercise?.name ?? exerciseNameSnapshot
    }

    var muscleGroup: MuscleGroup {
        if let exercise {
            return exercise.muscleGroup
        }
        return MuscleGroup(rawValue: muscleGroupRawSnapshot) ?? .fullBody
    }

    var sortedSets: [WorkoutSet] {
        (sets ?? []).sorted { $0.order < $1.order }
    }

    var completedSetCount: Int {
        sortedSets.filter(\.isCompleted).count
    }

    func totalVolume(in unit: WeightUnit) -> Double {
        sortedSets.reduce(0) { partial, set in
            guard set.isCompleted && set.setType.countsTowardVolume else { return partial }
            return partial + set.volume(in: unit)
        }
    }

    func bestSet(in unit: WeightUnit) -> WorkoutSet? {
        sortedSets
            .filter { $0.isCompleted && $0.reps > 0 }
            .max { $0.estimated1RM(in: unit) < $1.estimated1RM(in: unit) }
    }

    func workingSetNumber(for set: WorkoutSet) -> Int {
        var count = 0
        for item in sortedSets {
            if item.setType != .warmup {
                count += 1
            }
            if item.id == set.id {
                return max(1, count)
            }
        }
        return set.order + 1
    }
}
