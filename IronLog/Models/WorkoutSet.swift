import Foundation
import SwiftData

@Model
final class WorkoutSet {
    var id: UUID = UUID()
    var order: Int = 0
    var weight: Double = 0
    var unitRaw: String = WeightUnit.pounds.rawValue
    var reps: Int = 0
    var setTypeRaw: String = SetType.working.rawValue
    var isCompleted: Bool = false
    var completedAt: Date?

    var workoutExercise: WorkoutExercise?

    init(
        id: UUID = UUID(),
        order: Int,
        weight: Double = 0,
        unit: WeightUnit = .pounds,
        reps: Int = 0,
        setType: SetType = .working,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        workoutExercise: WorkoutExercise? = nil
    ) {
        self.id = id
        self.order = order
        self.weight = weight
        self.unitRaw = unit.rawValue
        self.reps = reps
        self.setTypeRaw = setType.rawValue
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.workoutExercise = workoutExercise
    }

    var unit: WeightUnit {
        get { WeightUnit(rawValue: unitRaw) ?? .pounds }
        set { unitRaw = newValue.rawValue }
    }

    var setType: SetType {
        get { SetType(rawValue: setTypeRaw) ?? .working }
        set { setTypeRaw = newValue.rawValue }
    }

    func weight(in targetUnit: WeightUnit) -> Double {
        unit.convert(weight, to: targetUnit)
    }

    func setWeight(_ newValue: Double, in inputUnit: WeightUnit) {
        weight = max(0, newValue)
        unit = inputUnit
    }

    func volume(in targetUnit: WeightUnit) -> Double {
        weight(in: targetUnit) * Double(max(0, reps))
    }

    /// Epley formula estimate for one-repetition maximum.
    func estimated1RM(in targetUnit: WeightUnit) -> Double {
        let converted = weight(in: targetUnit)
        guard converted > 0, reps > 0 else { return 0 }
        if reps == 1 { return converted }
        return converted * (1.0 + Double(reps) / 30.0)
    }
}
