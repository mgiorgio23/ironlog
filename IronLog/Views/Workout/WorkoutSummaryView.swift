import SwiftUI

struct CompletedWorkoutSummary: Identifiable, Sendable {
    let id = UUID()
    let title: String
    let duration: TimeInterval
    let exerciseCount: Int
    let completedSets: Int
    let totalVolume: Double
}

struct WorkoutSummaryView: View {
    @Environment(\.dismiss) private var dismiss

    let summary: CompletedWorkoutSummary
    let weightUnit: WeightUnit

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(IronTheme.success.opacity(0.15))
                    .frame(width: 72, height: 72)
                Image(systemName: "trophy.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(IronTheme.success)
            }
            .padding(.top, 8)

            VStack(spacing: 6) {
                Text("Workout Complete")
                    .font(.title2.weight(.bold))
                Text(summary.title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                MetricCard(
                    title: "Duration",
                    value: Formatters.shortDuration(summary.duration),
                    systemImage: "clock.fill",
                    tint: .orange
                )
                MetricCard(
                    title: "Volume",
                    value: Formatters.compactVolume(summary.totalVolume, unit: weightUnit),
                    systemImage: "scalemass.fill",
                    tint: .blue
                )
                MetricCard(
                    title: "Sets",
                    value: "\(summary.completedSets)",
                    systemImage: "checkmark.circle.fill",
                    tint: .green
                )
                MetricCard(
                    title: "Exercises",
                    value: "\(summary.exerciseCount)",
                    systemImage: "dumbbell.fill",
                    tint: .purple
                )
            }

            Button {
                dismiss()
            } label: {
                Text("Done")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(IronTheme.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .padding(20)
    }
}

#Preview {
    WorkoutSummaryView(
        summary: CompletedWorkoutSummary(
            title: "Push Day",
            duration: 2880,
            exerciseCount: 4,
            completedSets: 14,
            totalVolume: 12450
        ),
        weightUnit: .pounds
    )
}
