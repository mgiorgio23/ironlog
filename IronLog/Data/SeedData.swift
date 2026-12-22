import Foundation
import SwiftData

@MainActor
enum SeedData {
    struct ExerciseSeed: Sendable {
        let name: String
        let muscleGroup: MuscleGroup
        let equipment: String
    }

    static let defaultExercises: [ExerciseSeed] = [
        // Chest
        .init(name: "Bench Press", muscleGroup: .chest, equipment: "Barbell"),
        .init(name: "Incline Dumbbell Press", muscleGroup: .chest, equipment: "Dumbbell"),
        .init(name: "Dumbbell Fly", muscleGroup: .chest, equipment: "Dumbbell"),
        .init(name: "Cable Crossover", muscleGroup: .chest, equipment: "Cable"),
        .init(name: "Push-Up", muscleGroup: .chest, equipment: "Bodyweight"),
        .init(name: "Chest Dip", muscleGroup: .chest, equipment: "Bodyweight"),

        // Back
        .init(name: "Pull-Up", muscleGroup: .back, equipment: "Bodyweight"),
        .init(name: "Barbell Row", muscleGroup: .back, equipment: "Barbell"),
        .init(name: "Lat Pulldown", muscleGroup: .back, equipment: "Cable"),
        .init(name: "Seated Cable Row", muscleGroup: .back, equipment: "Cable"),
        .init(name: "Single-Arm Dumbbell Row", muscleGroup: .back, equipment: "Dumbbell"),
        .init(name: "Deadlift", muscleGroup: .back, equipment: "Barbell"),

        // Shoulders
        .init(name: "Overhead Press", muscleGroup: .shoulders, equipment: "Barbell"),
        .init(name: "Seated Dumbbell Press", muscleGroup: .shoulders, equipment: "Dumbbell"),
        .init(name: "Lateral Raise", muscleGroup: .shoulders, equipment: "Dumbbell"),
        .init(name: "Face Pull", muscleGroup: .shoulders, equipment: "Cable"),
        .init(name: "Rear Delt Fly", muscleGroup: .shoulders, equipment: "Dumbbell"),

        // Biceps
        .init(name: "Barbell Curl", muscleGroup: .biceps, equipment: "Barbell"),
        .init(name: "Dumbbell Hammer Curl", muscleGroup: .biceps, equipment: "Dumbbell"),
        .init(name: "Incline Dumbbell Curl", muscleGroup: .biceps, equipment: "Dumbbell"),
        .init(name: "Cable Curl", muscleGroup: .biceps, equipment: "Cable"),

        // Triceps
        .init(name: "Triceps Pushdown", muscleGroup: .triceps, equipment: "Cable"),
        .init(name: "Overhead Triceps Extension", muscleGroup: .triceps, equipment: "Cable"),
        .init(name: "Skull Crusher", muscleGroup: .triceps, equipment: "EZ Bar"),
        .init(name: "Close-Grip Bench Press", muscleGroup: .triceps, equipment: "Barbell"),

        // Quads
        .init(name: "Back Squat", muscleGroup: .quads, equipment: "Barbell"),
        .init(name: "Leg Press", muscleGroup: .quads, equipment: "Machine"),
        .init(name: "Bulgarian Split Squat", muscleGroup: .quads, equipment: "Dumbbell"),
        .init(name: "Leg Extension", muscleGroup: .quads, equipment: "Machine"),
        .init(name: "Walking Lunge", muscleGroup: .quads, equipment: "Dumbbell"),

        // Hamstrings
        .init(name: "Romanian Deadlift", muscleGroup: .hamstrings, equipment: "Barbell"),
        .init(name: "Lying Leg Curl", muscleGroup: .hamstrings, equipment: "Machine"),
        .init(name: "Seated Leg Curl", muscleGroup: .hamstrings, equipment: "Machine"),

        // Glutes
        .init(name: "Hip Thrust", muscleGroup: .glutes, equipment: "Barbell"),
        .init(name: "Cable Kickback", muscleGroup: .glutes, equipment: "Cable"),

        // Calves
        .init(name: "Standing Calf Raise", muscleGroup: .calves, equipment: "Machine"),
        .init(name: "Seated Calf Raise", muscleGroup: .calves, equipment: "Machine"),

        // Core
        .init(name: "Plank", muscleGroup: .core, equipment: "Bodyweight"),
        .init(name: "Hanging Leg Raise", muscleGroup: .core, equipment: "Bodyweight"),
        .init(name: "Cable Crunch", muscleGroup: .core, equipment: "Cable"),

        // Cardio
        .init(name: "Treadmill Run", muscleGroup: .cardio, equipment: "Cardio"),
        .init(name: "Rowing Machine", muscleGroup: .cardio, equipment: "Cardio"),
        .init(name: "Assault Bike", muscleGroup: .cardio, equipment: "Cardio")
    ]

    /// Seeds default exercises once if the store has no exercises yet.
    static func seedIfNeeded(in context: ModelContext) {
        let descriptor = FetchDescriptor<Exercise>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        for item in defaultExercises {
            let exercise = Exercise(
                name: item.name,
                muscleGroup: item.muscleGroup,
                equipment: item.equipment,
                isCustom: false
            )
            context.insert(exercise)
        }
        try? context.save()
    }

    #if DEBUG
    static func makePreviewContainer() -> ModelContainer {
        let schema = Schema([
            Exercise.self,
            Workout.self,
            WorkoutExercise.self,
            WorkoutSet.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        guard let container = try? ModelContainer(for: schema, configurations: [configuration]) else {
            fatalError("Failed to create in-memory preview container")
        }

        let context = container.mainContext
        seedIfNeeded(in: context)

        let exercises = (try? context.fetch(FetchDescriptor<Exercise>())) ?? []
        let bench = exercises.first { $0.name == "Bench Press" }
        let ohp = exercises.first { $0.name == "Overhead Press" }
        let pushdown = exercises.first { $0.name == "Triceps Pushdown" }

        let pastStart = Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date()
        let pastEnd = Calendar.current.date(byAdding: .minute, value: 48, to: pastStart) ?? Date()

        let sampleWorkout = Workout(
            title: "Push Day",
            startedAt: pastStart,
            completedAt: pastEnd,
            notes: "Felt strong on top bench set."
        )
        context.insert(sampleWorkout)

        if let bench {
            let entry = WorkoutExercise(order: 0, exercise: bench, workout: sampleWorkout)
            context.insert(entry)
            let s1 = WorkoutSet(order: 0, weight: 135, unit: .pounds, reps: 10, setType: .warmup, isCompleted: true, completedAt: pastStart, workoutExercise: entry)
            let s2 = WorkoutSet(order: 1, weight: 185, unit: .pounds, reps: 5, setType: .working, isCompleted: true, completedAt: pastStart, workoutExercise: entry)
            let s3 = WorkoutSet(order: 2, weight: 185, unit: .pounds, reps: 5, setType: .working, isCompleted: true, completedAt: pastStart, workoutExercise: entry)
            let s4 = WorkoutSet(order: 3, weight: 185, unit: .pounds, reps: 5, setType: .working, isCompleted: true, completedAt: pastStart, workoutExercise: entry)
            [s1, s2, s3, s4].forEach { context.insert($0) }
        }

        if let ohp {
            let entry = WorkoutExercise(order: 1, exercise: ohp, workout: sampleWorkout)
            context.insert(entry)
            let s1 = WorkoutSet(order: 0, weight: 95, unit: .pounds, reps: 8, setType: .working, isCompleted: true, completedAt: pastStart, workoutExercise: entry)
            let s2 = WorkoutSet(order: 1, weight: 95, unit: .pounds, reps: 8, setType: .working, isCompleted: true, completedAt: pastStart, workoutExercise: entry)
            [s1, s2].forEach { context.insert($0) }
        }

        if let pushdown {
            let entry = WorkoutExercise(order: 2, exercise: pushdown, workout: sampleWorkout)
            context.insert(entry)
            let s1 = WorkoutSet(order: 0, weight: 60, unit: .pounds, reps: 12, setType: .working, isCompleted: true, completedAt: pastStart, workoutExercise: entry)
            let s2 = WorkoutSet(order: 1, weight: 65, unit: .pounds, reps: 10, setType: .working, isCompleted: true, completedAt: pastStart, workoutExercise: entry)
            [s1, s2].forEach { context.insert($0) }
        }

        try? context.save()
        return container
    }
    #endif
}
