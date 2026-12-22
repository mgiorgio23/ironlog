import SwiftUI

enum IronTheme {
    static let accent = Color(red: 1.0, green: 0.35, blue: 0.12)
    static let success = Color.green
    static let cardBackground = Color(.secondarySystemGroupedBackground)
    static let groupedBackground = Color(.systemGroupedBackground)
    static let subtleFill = Color(.tertiarySystemFill)
}

extension MuscleGroup {
    var tint: Color {
        switch self {
        case .chest: return .orange
        case .back: return .blue
        case .shoulders: return .indigo
        case .biceps: return .purple
        case .triceps: return .pink
        case .quads: return .green
        case .hamstrings: return .teal
        case .glutes: return .red
        case .calves: return .mint
        case .core: return .yellow
        case .cardio: return .cyan
        case .fullBody: return IronTheme.accent
        }
    }
}
