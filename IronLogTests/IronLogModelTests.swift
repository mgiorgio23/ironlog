import XCTest
import SwiftData
@testable import IronLog

final class IronLogModelTests: XCTestCase {
    func testWeightUnitConversionAndFormatting() {
        XCTAssertEqual(WeightUnit.pounds.convert(100, to: .pounds), 100)
        XCTAssertEqual(WeightUnit.kilograms.convert(100, to: .pounds), 220.46226218, accuracy: 0.001)
        XCTAssertEqual(WeightUnit.pounds.convert(220.46226218, to: .kilograms), 100, accuracy: 0.001)
        XCTAssertEqual(WeightUnit.format(135.0), "135")
        XCTAssertEqual(WeightUnit.format(137.5), "137.5")
        XCTAssertEqual(WeightUnit.format(137.54), "137.5")
    }

    func testSetVolumeAndEstimated1RM() {
        let single = WorkoutSet(order: 0, weight: 225, unit: .pounds, reps: 1, setType: .working, isCompleted: true)
        XCTAssertEqual(single.volume(in: .pounds), 225)
        XCTAssertEqual(single.estimated1RM(in: .pounds), 225)

        let working = WorkoutSet(order: 1, weight: 185, unit: .pounds, reps: 5, setType: .working, isCompleted: true)
        XCTAssertEqual(working.volume(in: .pounds), 925)
        XCTAssertEqual(working.estimated1RM(in: .pounds), 185 * (1 + 5.0 / 30.0), accuracy: 0.01)
    }

    func testFormatters() {
        XCTAssertEqual(Formatters.elapsed(65), "1:05")
        XCTAssertEqual(Formatters.elapsed(3661), "1:01:01")
        XCTAssertEqual(Formatters.shortDuration(2880), "48m")
        XCTAssertEqual(Formatters.shortDuration(4320), "1h 12m")
        XCTAssertEqual(Formatters.compactVolume(850, unit: .pounds), "850 lb")
        XCTAssertEqual(Formatters.compactVolume(12450, unit: .pounds), "12.4k lb")
        XCTAssertEqual(Formatters.previousHint(weight: 185, reps: 5), "185×5")
    }

    @MainActor
    func testSeedDataIsIdempotentAndWorkoutTotalsExcludeWarmups() throws {
        let schema = Schema([
            Exercise.self,
            Workout.self,
            WorkoutExercise.self,
            WorkoutSet.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext

        SeedData.seedIfNeeded(in: context)
        let firstCount = try context.fetchCount(FetchDescriptor<Exercise>())
        XCTAssertGreaterThan(firstCount, 30)

        SeedData.seedIfNeeded(in: context)
        let secondCount = try context.fetchCount(FetchDescriptor<Exercise>())
        XCTAssertEqual(firstCount, secondCount)

        let bench = try XCTUnwrap(context.fetch(FetchDescriptor<Exercise>()).first { $0.name == "Bench Press" })
        let workout = WorkoutService.startEmptyWorkout(in: context)
        WorkoutService.addExercises([bench], to: workout, completedWorkouts: [], defaultUnit: .pounds, in: context)

        let entry = try XCTUnwrap(workout.sortedEntries.first)
        let warmup = try XCTUnwrap(entry.sortedSets.first)
        warmup.setWeight(135, in: .pounds)
        warmup.reps = 10
        warmup.setType = .warmup
        warmup.isCompleted = true

        let working = WorkoutService.addSet(to: entry, defaultUnit: .pounds, in: context)
        working.setWeight(185, in: .pounds)
        working.reps = 5
        working.setType = .working
        working.isCompleted = true

        let skipped = WorkoutService.addSet(to: entry, defaultUnit: .pounds, in: context)
        skipped.setWeight(185, in: .pounds)
        skipped.reps = 5
        skipped.setType = .working
        skipped.isCompleted = false

        XCTAssertEqual(workout.completedSetCount, 2)
        XCTAssertEqual(workout.totalSetCount, 3)
        XCTAssertEqual(workout.totalVolume(in: .pounds), 925)
        XCTAssertEqual(entry.workingSetNumber(for: working), 1)
        XCTAssertEqual(entry.workingSetNumber(for: skipped), 2)

        WorkoutService.finishWorkout(workout, dropIncompleteSets: true, markIncompleteComplete: false, in: context)
        XCTAssertFalse(workout.isActive)
        XCTAssertEqual(workout.totalSetCount, 2)
    }

    @MainActor
    func testRepeatWorkoutCopiesSetsAsIncomplete() throws {
        let schema = Schema([
            Exercise.self,
            Workout.self,
            WorkoutExercise.self,
            WorkoutSet.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext

        let squat = Exercise(name: "Back Squat", muscleGroup: .quads, equipment: "Barbell")
        context.insert(squat)

        let original = Workout(title: "Leg Day", startedAt: Date().addingTimeInterval(-3600), completedAt: Date())
        context.insert(original)
        let entry = WorkoutExercise(order: 0, exercise: squat, workout: original)
        context.insert(entry)
        let set = WorkoutSet(order: 0, weight: 225, unit: .pounds, reps: 5, setType: .working, isCompleted: true, workoutExercise: entry)
        context.insert(set)
        try context.save()

        let repeated = WorkoutService.repeatWorkout(original, defaultUnit: .pounds, in: context)
        XCTAssertTrue(repeated.isActive)
        XCTAssertEqual(repeated.title, "Leg Day")
        XCTAssertEqual(repeated.sortedEntries.count, 1)
        let copiedSet = try XCTUnwrap(repeated.sortedEntries.first?.sortedSets.first)
        XCTAssertEqual(copiedSet.weight, 225)
        XCTAssertEqual(copiedSet.reps, 5)
        XCTAssertFalse(copiedSet.isCompleted)
    }
}
