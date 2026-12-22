import Foundation
import SwiftData

@Model
final class Exercise {
    var id: UUID = UUID()
    var name: String = ""
    var muscleGroupRaw: String = MuscleGroup.fullBody.rawValue
    var equipment: String = "Barbell"
    var notes: String = ""
    var isCustom: Bool = false
    var isFavorite: Bool = false
    var createdAt: Date = Date()

    @Relationship(deleteRule: .nullify, inverse: \WorkoutExercise.exercise)
    var workoutEntries: [WorkoutExercise]? = []

    init(
        id: UUID = UUID(),
        name: String,
        muscleGroup: MuscleGroup,
        equipment: String = "Barbell",
        notes: String = "",
        isCustom: Bool = false,
        isFavorite: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.muscleGroupRaw = muscleGroup.rawValue
        self.equipment = equipment
        self.notes = notes
        self.isCustom = isCustom
        self.isFavorite = isFavorite
        self.createdAt = createdAt
    }

    var muscleGroup: MuscleGroup {
        get { MuscleGroup(rawValue: muscleGroupRaw) ?? .fullBody }
        set { muscleGroupRaw = newValue.rawValue }
    }

    static let equipmentOptions: [String] = [
        "Barbell",
        "Dumbbell",
        "Machine",
        "Cable",
        "Bodyweight",
        "Kettlebell",
        "EZ Bar",
        "Smith Machine",
        "Band",
        "Cardio"
    ]
}
