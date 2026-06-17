import SwiftUI
import Combine
import UIKit

struct ContentView: View {
    @AppStorage("personalbest.onboarding.completed") private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
            }
        }
        .animation(.easeInOut(duration: 0.35), value: hasCompletedOnboarding)
    }
}

private struct MainTabView: View {
    @StateObject private var store = ExerciseStore()
    @StateObject private var tabCoordinator = TabCoordinator()
    @AppStorage("personalbest.theme.mode") private var themeMode = "dark"

    var body: some View {
        TabView(selection: $tabCoordinator.selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(TabCoordinator.Tab.home.rawValue)

            ExerciseListView()
                .tabItem {
                    Label("Exercises", systemImage: "figure.strengthtraining.traditional")
                }
                .tag(TabCoordinator.Tab.exercises.rawValue)

            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.xyaxis.line")
                }
                .tag(TabCoordinator.Tab.stats.rawValue)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(TabCoordinator.Tab.settings.rawValue)
        }
        .tint(AppColors.accent)
        .preferredColorScheme(selectedColorScheme)
        .environmentObject(store)
        .environmentObject(tabCoordinator)
        .onAppear(perform: configureTabBar)
    }

    private var selectedColorScheme: ColorScheme? {
        switch themeMode {
        case "light": return .light
        case "system": return nil
        default: return .dark
        }
    }

    private func configureTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(AppColors.background)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    ContentView()
}
