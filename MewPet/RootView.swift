import SwiftUI
import Combine
import PetCore
import PetShared

enum AppTab: String, CaseIterable, Identifiable {
    case home, tasks, activities, wardrobe, progress

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Главная"
        case .tasks: return "Задачи"
        case .activities: return "Активности"
        case .wardrobe: return "Гардероб"
        case .progress: return "Прогресс"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .tasks: return "checklist"
        case .activities: return "square.grid.2x2.fill"
        case .wardrobe: return "tshirt.fill"
        case .progress: return "chart.bar.fill"
        }
    }
}

struct RootView: View {
    @Environment(PetEngine.self) private var engine
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab: AppTab = .home
    @State private var showSettings = false
    private let clock = Timer.publish(every: 0.12, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Mew.bg, Color(hex: "FFEBD6")], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            Group {
                switch tab {
                case .home:
                    HomeView(
                        openSettings: { showSettings = true },
                        openTab: { tab = $0 }
                    )
                case .tasks:
                    TasksScreen()
                case .activities:
                    ActivitiesScreen()
                case .wardrobe:
                    WardrobeScreen()
                case .progress:
                    ProgressScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            MewTabBar(selection: $tab)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .onReceive(clock) { date in
            engine.tick(now: date)
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                engine.wake()
            case .background:
                engine.persistNow()
            case .inactive:
                break
            @unknown default:
                break
            }
        }
        .preferredColorScheme(.light)
    }
}

struct MewTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { item in
                Button {
                    selection = item
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 17, weight: .semibold))
                        Text(item.title)
                            .font(.system(size: 10, weight: selection == item ? .bold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .foregroundStyle(selection == item ? Mew.orange : Mew.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 4)
        .padding(.bottom, 4)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .background(Mew.card.opacity(0.70), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.75), lineWidth: 1)
        )
        .shadow(color: Mew.shadow, radius: 16, x: 0, y: 8)
        .padding(.horizontal, 14)
        .padding(.bottom, 4)
    }
}
