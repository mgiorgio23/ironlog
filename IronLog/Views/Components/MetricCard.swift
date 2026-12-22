import SwiftUI

struct MetricCard: View {
    let title: String
    let value: String
    let systemImage: String
    var tint: Color = IronTheme.accent

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Text(value)
                .font(.title3.weight(.bold).monospacedDigit())
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct MuscleGroupTag: View {
    let muscleGroup: MuscleGroup

    var body: some View {
        Text(muscleGroup.displayName)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(muscleGroup.tint)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(muscleGroup.tint.opacity(0.14), in: Capsule())
    }
}
