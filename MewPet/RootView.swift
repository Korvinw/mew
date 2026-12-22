import SwiftUI
import Combine
import PetCore
import PetShared

struct RootView: View {
    @Environment(PetEngine.self) private var engine
    @Environment(\.scenePhase) private var scenePhase
    @State private var showSettings = false
    @State private var showStats = false
    private let clock = Timer.publish(every: 0.12, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    RoomView()
                        .frame(height: 350)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                        .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
                    ActionBar()
                    TimerCardView()
                    TasksCardView()
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 28)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(engine.state.petName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showStats = true
                    } label: {
                        Image(systemName: "chart.bar.fill")
                    }
                    .accessibilityLabel("Статистика")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                    .accessibilityLabel("Настройки")
                }
            }
            .tint(AppTheme.accent)
            .sheet(isPresented: $showStats) {
                StatsView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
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
    }
}
