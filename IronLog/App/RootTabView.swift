import SwiftUI
import SwiftData

struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<Workout> { $0.completedAt == nil },
        sort: \Workout.startedAt,
        order: .reverse
    ) private var activeWorkouts: [Workout]

    @AppStorage("weightUnit") private var weightUnitRaw: String = WeightUnit.pounds.rawValue
    @State private var selectedTab: Tab = .workout
    @State private var isShowingActiveWorkout = false
    @State private var completedSummary: CompletedWorkoutSummary?

    enum Tab: Hashable {
        case workout
        case history
        case exercises
    }

    private var activeWorkout: Workout? {
        activeWorkouts.first
    }

    private var weightUnit: WeightUnit {
        WeightUnit(rawValue: weightUnitRaw) ?? .pounds
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                WorkoutTabView(
                    activeWorkout: activeWorkout,
                    weightUnit: weightUnit,
                    onStartOrResume: { workout in
                        if workout != nil {
                            isShowingActiveWorkout = true
                        }
                    }
                )
                .tabItem {
                    Label("Workout", systemImage: "dumbbell.fill")
                }
                .tag(Tab.workout)

                HistoryTabView(
                    weightUnit: weightUnit,
                    onRepeatWorkout: { source in
                        if activeWorkout == nil {
                            _ = WorkoutService.repeatWorkout(source, defaultUnit: weightUnit, in: modelContext)
                        }
                        selectedTab = .workout
                        isShowingActiveWorkout = true
                    }
                )
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
                .tag(Tab.history)

                ExercisesTabView(weightUnit: weightUnit)
                    .tabItem {
                        Label("Exercises", systemImage: "list.bullet.clipboard")
                    }
                    .tag(Tab.exercises)
            }

            if let activeWorkout, !isShowingActiveWorkout {
                ActiveWorkoutMiniBar(workout: activeWorkout, weightUnit: weightUnit) {
                    isShowingActiveWorkout = true
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 56)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.3), value: activeWorkout != nil && !isShowingActiveWorkout)
        .sheet(isPresented: $isShowingActiveWorkout) {
            if let activeWorkout {
                ActiveWorkoutView(
                    workout: activeWorkout,
                    weightUnit: weightUnit,
                    onFinish: { summary in
                        isShowingActiveWorkout = false
                        completedSummary = summary
                    },
                    onDiscard: {
                        isShowingActiveWorkout = false
                    }
                )
                .interactiveDismissDisabled(false)
            }
        }
        .sheet(item: $completedSummary) { summary in
            WorkoutSummaryView(summary: summary, weightUnit: weightUnit)
                .presentationDetents([.medium])
        }
        .task {
            SeedData.seedIfNeeded(in: modelContext)
        }
    }
}

#Preview {
    RootTabView()
        .tint(IronTheme.accent)
        .modelContainer(SeedData.makePreviewContainer())
}
