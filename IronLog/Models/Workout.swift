import Foundation
import SwiftData

@Model
final class Workout {
    var id: UUID = UUID()
    var title: String = "Workout"
    var startedAt: Date = Date()
    var completedAt: Date?
    var notes: String = ""

    @Relationship(deleteRule: .cascade, inverse: \WorkoutExercise.workout)
    var entries: [WorkoutExercise]? = []

    init(
        id: UUID = UUID(),
        title: String = Workout.defaultTitle(),
        startedAt: Date = Date(),
        completedAt: Date? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.notes = notes
    }

    var isActive: Bool {
        completedAt == nil
    }

    var sortedEntries: [WorkoutExercise] {
        (entries ?? []).sorted { $0.order < $1.order }
    }

    func duration(relativeTo now: Date = Date()) -> TimeInterval {
        let end = completedAt ?? now
        return max(0, end.timeIntervalSince(startedAt))
    }

    var completedSetCount: Int {
        sortedEntries.reduce(0) { $0 + $1.completedSetCount }
    }

    var totalSetCount: Int {
        sortedEntries.reduce(0) { $0 + $1.sortedSets.count }
    }

    func totalVolume(in unit: WeightUnit) -> Double {
        sortedEntries.reduce(0) { $0 + $1.totalVolume(in: unit) }
    }

    static func defaultTitle(for date: Date = Date()) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 4..<12: return "Morning Workout"
        case 12..<17: return "Afternoon Workout"
        case 17..<22: return "Evening Workout"
        default: return "Late Night Workout"
        }
    }
}
