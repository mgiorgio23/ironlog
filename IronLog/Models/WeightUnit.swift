import Foundation

enum WeightUnit: String, Codable, CaseIterable, Identifiable, Sendable {
    case pounds = "lb"
    case kilograms = "kg"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .pounds: return "Pounds (lb)"
        case .kilograms: return "Kilograms (kg)"
        }
    }

    var shortLabel: String {
        rawValue.uppercased()
    }

    static let poundsPerKilogram: Double = 2.2046226218

    func convert(_ value: Double, to target: WeightUnit) -> Double {
        if self == target { return value }
        switch (self, target) {
        case (.pounds, .kilograms):
            return value / Self.poundsPerKilogram
        case (.kilograms, .pounds):
            return value * Self.poundsPerKilogram
        default:
            return value
        }
    }

    static func format(_ value: Double) -> String {
        let rounded = (value * 10).rounded() / 10
        if rounded.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", rounded)
        }
        return String(format: "%.1f", rounded)
    }
}

enum SetType: String, Codable, CaseIterable, Identifiable, Sendable {
    case warmup
    case working
    case drop
    case failure

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .warmup: return "Warm-up"
        case .working: return "Working"
        case .drop: return "Drop Set"
        case .failure: return "Failure"
        }
    }

    var badgeLabel: String? {
        switch self {
        case .warmup: return "W"
        case .working: return nil
        case .drop: return "D"
        case .failure: return "F"
        }
    }

    var countsTowardVolume: Bool {
        self != .warmup
    }
}
