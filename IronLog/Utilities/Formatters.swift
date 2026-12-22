import Foundation

enum Formatters {
    /// Formats elapsed workout duration as `m:ss` under an hour, or `h:mm:ss` once >= 1 hour.
    static func elapsed(_ interval: TimeInterval) -> String {
        let totalSeconds = max(0, Int(interval))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }

    /// Formats completed workout duration concisely, e.g. `48m` or `1h 12m`.
    static func shortDuration(_ interval: TimeInterval) -> String {
        let totalMinutes = max(1, Int(interval / 60))
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 {
            return minutes > 0 ? "\(hours)h \(minutes)m" : "\(hours)h"
        }
        return "\(minutes)m"
    }

    /// Formats volume compactly, e.g. `850 lb`, `12.4k lb`.
    static func compactVolume(_ volume: Double, unit: WeightUnit) -> String {
        let value = max(0, volume)
        if value >= 10_000 {
            return String(format: "%.1fk %@", value / 1000.0, unit.rawValue)
        }
        return "\(WeightUnit.format(value)) \(unit.rawValue)"
    }

    /// Formats a set summary like `185 lb × 5`.
    static func setSummary(weight: Double, reps: Int, unit: WeightUnit) -> String {
        "\(WeightUnit.format(weight)) \(unit.rawValue) × \(reps)"
    }

    /// Formats a compact previous-set hint like `185×5`.
    static func previousHint(weight: Double, reps: Int) -> String {
        "\(WeightUnit.format(weight))×\(reps)"
    }

    static func workoutDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    static func monthSectionTitle(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: date)
    }

    static func dayShort(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: date)
    }
}
