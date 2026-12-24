import SwiftUI

/// The five tabs, plus the workout screen and a "resume" bar while a workout runs.
struct MainTabView: View {
    @Environment(Navigator.self) private var navigator
    @Environment(StateStore.self) private var store
    @Environment(ExerciseCatalog.self) private var catalog

    var body: some View {
        @Bindable var navigator = navigator
        TabView(selection: $navigator.selectedTab) {
            Tab("Home", systemImage: "house", value: AppTab.today) {
                TodayView()
            }
            Tab("Plan", systemImage: "calendar", value: AppTab.plan) {
                PlanView()
            }
            Tab("Routines", systemImage: "list.bullet.clipboard", value: AppTab.routines) {
                RoutinesView()
            }
            Tab("Progress", systemImage: "chart.bar.xaxis", value: AppTab.progress) {
                ProgressScreen()
            }
            Tab("Profile", systemImage: "person", value: AppTab.profile) {
                ProfileView()
            }
        }
        .tabViewBottomAccessory(isEnabled: store.state.activeWorkout != nil) {
            ActiveWorkoutAccessory()
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .tint(Color.brand)
        // The muscle maps on every tab read the catalog.
        .task { await catalog.loadIfNeeded() }
        .fullScreenCover(isPresented: $navigator.isWorkoutPresented) {
            WorkoutView()
        }
    }
}
