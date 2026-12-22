import SwiftUI
import SwiftData

struct WorkoutTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<Workout> { $0.completedAt != nil },
        sort: \Workout.completedAt,
        order: .reverse
    ) private var completedWorkouts: [Workout]

    let activeWorkout: Workout?
    let weightUnit: WeightUnit
    let onStartOrResume: (Workout?) -> Void

    @State private var isShowingSettings = false

    private var workoutsThisWeek: [Workout] {
        guard let weekStart = Calendar.current.date(byAdding: .day, value: -7, to: Date()) else {
            return []
        }
        return completedWorkouts.filter { ($0.completedAt ?? .distantPast) >= weekStart }
    }

    private var setsThisWeek: Int {
        workoutsThisWeek.reduce(0) { $0 + $1.completedSetCount }
    }

    private var volumeThisWeek: Double {
        workoutsThisWeek.reduce(0) { $0 + $1.totalVolume(in: weightUnit) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    weeklySummarySection
                    primaryActionSection
                    recentWorkoutsSection
                }
                .padding()
                .padding(.bottom, activeWorkout != nil ? 76 : 16)
            }
            .background(IronTheme.groupedBackground)
            .navigationTitle("IronLog")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView()
            }
        }
    }

    private var weeklySummarySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Last 7 Days")
                .font(.headline)

            HStack(spacing: 10) {
                MetricCard(
                    title: "Workouts",
                    value: "\(workoutsThisWeek.count)",
                    systemImage: "flame.fill",
                    tint: IronTheme.accent
                )
                MetricCard(
                    title: "Sets",
                    value: "\(setsThisWeek)",
                    systemImage: "checkmark.circle.fill",
                    tint: .green
                )
                MetricCard(
                    title: "Volume",
                    value: Formatters.compactVolume(volumeThisWeek, unit: weightUnit),
                    systemImage: "scalemass.fill",
                    tint: .blue
                )
            }
        }
    }

    private var primaryActionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let activeWorkout {
                Button {
                    onStartOrResume(activeWorkout)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Label("Workout in Progress", systemImage: "bolt.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.9))
                            Text(activeWorkout.title)
                                .font(.title3.weight(.bold))
                                .foregroundStyle(.white)
                            TimelineView(.periodic(from: .now, by: 1)) { context in
                                Text("\(Formatters.elapsed(activeWorkout.duration(relativeTo: context.date))) • \(activeWorkout.completedSetCount) sets logged")
                                    .font(.subheadline.monospacedDigit())
                                    .foregroundStyle(.white.opacity(0.9))
                            }
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.headline)
                            .foregroundStyle(.white)
                    }
                    .padding(18)
                    .background(IronTheme.accent, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    let workout = WorkoutService.startEmptyWorkout(in: modelContext)
                    onStartOrResume(workout)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                        Text("Start Empty Workout")
                            .font(.headline)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(IronTheme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var recentWorkoutsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Repeat")
                .font(.headline)

            if completedWorkouts.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("No workouts logged yet")
                        .font(.subheadline.weight(.semibold))
                    Text("Start your first session above. Once you finish a workout, you can repeat it in one tap right here.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                ForEach(Array(completedWorkouts.prefix(3))) { workout in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(workout.title)
                                    .font(.headline)
                                if let completedAt = workout.completedAt {
                                    Text(Formatters.dayShort(completedAt))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Button {
                                if activeWorkout != nil {
                                    onStartOrResume(activeWorkout)
                                } else {
                                    let copied = WorkoutService.repeatWorkout(
                                        workout,
                                        defaultUnit: weightUnit,
                                        in: modelContext
                                    )
                                    onStartOrResume(copied)
                                }
                            } label: {
                                Text(activeWorkout != nil ? "Resume" : "Repeat")
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(IronTheme.accent.opacity(0.14), in: Capsule())
                                    .foregroundStyle(IronTheme.accent)
                            }
                            .buttonStyle(.plain)
                        }

                        let previewNames = workout.sortedEntries.prefix(3).map(\.displayName).joined(separator: " • ")
                        if !previewNames.isEmpty {
                            Text(previewNames)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        HStack(spacing: 12) {
                            Label(Formatters.shortDuration(workout.duration()), systemImage: "clock")
                            Label("\(workout.completedSetCount) sets", systemImage: "checkmark.circle")
                            Label(Formatters.compactVolume(workout.totalVolume(in: weightUnit), unit: weightUnit), systemImage: "scalemass")
                        }
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    }
                    .padding(14)
                    .background(IronTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
    }
}

#Preview {
    WorkoutTabView(activeWorkout: nil, weightUnit: .pounds, onStartOrResume: { _ in })
        .tint(IronTheme.accent)
        .modelContainer(SeedData.makePreviewContainer())
}
