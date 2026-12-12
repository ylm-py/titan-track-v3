import SwiftUI

/// The five tabs, plus the workout screen and a "resume" bar while a workout runs.
struct MainTabView: View {
    @Environment(Navigator.self) private var navigator
    @Environment(StateStore.self) private var store

    var body: some View {
        @Bindable var navigator = navigator
        TabView(selection: $navigator.selectedTab) {
            Tab("Today", systemImage: "flame", value: AppTab.today) {
                TodayView()
            }
            Tab("Plan", systemImage: "calendar", value: AppTab.plan) {
                PlanView()
            }
            Tab("Routines", systemImage: "list.bullet.clipboard", value: AppTab.routines) {
                RoutinesView()
            }
            Tab("History", systemImage: "clock.arrow.circlepath", value: AppTab.history) {
                HistoryView()
            }
            Tab("Profile", systemImage: "person", value: AppTab.profile) {
                ProfileView()
            }
        }
        .tabViewBottomAccessory(isEnabled: store.state.activeWorkout != nil) {
            ActiveWorkoutAccessory()
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .fullScreenCover(isPresented: $navigator.isWorkoutPresented) {
            WorkoutView()
        }
    }
}
