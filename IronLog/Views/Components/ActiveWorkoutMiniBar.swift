import SwiftUI

struct ActiveWorkoutMiniBar: View {
    let workout: Workout
    let weightUnit: WeightUnit
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Circle()
                    .fill(IronTheme.accent)
                    .frame(width: 10, height: 10)

                VStack(alignment: .leading, spacing: 2) {
                    Text(workout.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        HStack(spacing: 6) {
                            Text(Formatters.elapsed(workout.duration(relativeTo: context.date)))
                                .monospacedDigit()
                            Text("•")
                            Text("\(workout.completedSetCount) sets")
                            Text("•")
                            Text(Formatters.compactVolume(workout.totalVolume(in: weightUnit), unit: weightUnit))
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Label("Resume", systemImage: "chevron.up")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(IronTheme.accent, in: Capsule())
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(IronTheme.accent.opacity(0.35), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.14), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Resume active workout \(workout.title)")
    }
}
