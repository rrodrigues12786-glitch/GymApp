// GymApp — ContentView.swift

import SwiftUI
import SwiftData

enum GymTab: Int, CaseIterable, Identifiable {
    case home, discover, stats, profile
    var id: Int { rawValue }

    var icon: String {
        switch self {
        case .home:     return "house.fill"
        case .discover: return "magnifyingglass"
        case .stats:    return "chart.bar.fill"
        case .profile:  return "person.fill"
        }
    }
}

struct ContentView: View {
    @State private var selectedTab: GymTab = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            GymBottomNav(selected: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }

    @ViewBuilder
    private var content: some View {
        switch selectedTab {
        case .home:     HomeView()
        case .discover: ExploreView()
        case .stats:    StatsView()
        case .profile:  ProfileView()
        }
    }
}

struct GymBottomNav: View {
    @Binding var selected: GymTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(GymTab.allCases) { tab in
                Button {
                    selected = tab
                } label: {
                    NavIconButton(icon: tab.icon, isActive: selected == tab)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, 10)
        .padding(.horizontal, 16)
        .padding(.bottom, 14)
        .background(
            backgroundFill
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.black.opacity(0.07))
                        .frame(height: 1)
                }
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private var backgroundFill: Color {
        selected == .discover ? Color.white : Color.gymSurface
    }
}

private struct NavIconButton: View {
    let icon: String
    let isActive: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 11)
                .fill(isActive ? Color.gymDark : Color.clear)
                .frame(width: 38, height: 38)

            Image(systemName: icon)
                .resizable()
                .scaledToFit()
                .frame(width: 19, height: 19)
                .foregroundStyle(isActive ? .white : Color(hex: "#AAAAAA"))
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            SavedExercise.self,
            WorkoutRoutine.self,
            RoutineExercise.self,
            WorkoutLog.self,
            Achievement.self,
            RecentSearch.self
        ], inMemory: true)
}
