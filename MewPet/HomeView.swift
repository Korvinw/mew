import SwiftUI
import PetCore
import PetShared

struct HomeView: View {
    @Environment(PetEngine.self) private var engine
    let openSettings: () -> Void
    let openTab: (AppTab) -> Void

    private var state: PetState { engine.state }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                header
                needsRow
                RoomView()
                    .frame(height: 340)
                    .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                    .shadow(color: Mew.shadow, radius: 16, x: 0, y: 8)
                actionRow
                TimerCardView()
                tasksCard
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
            .padding(.bottom, 120)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 8) {
            Text(state.petName)
                .font(.system(size: 27, weight: .heavy, design: .rounded))
                .foregroundStyle(Mew.ink)
                .lineLimit(1)
            Image(systemName: state.look.gender == .girl ? "female" : "male")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Mew.orange)
                .frame(width: 24, height: 24)
                .background(Mew.orangeSoft, in: Circle())
                .accessibilityHidden(true)
            Spacer()
            Button(action: openSettings) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Mew.ink.opacity(0.8))
                    .frame(width: 40, height: 40)
                    .background(Mew.card, in: Circle())
                    .shadow(color: Mew.shadow, radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Настройки")
        }
        .padding(.top, 4)
    }

    // MARK: Needs

    private var needsRow: some View {
        HStack(spacing: 8) {
            ForEach(NeedKind.allCases, id: \.self) { kind in
                HStack(spacing: 5) {
                    Image(systemName: kind.icon)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(needColor(kind))
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Mew.line)
                            Capsule()
                                .fill(needColor(kind))
                                .frame(width: max(4, geo.size.width * CGFloat(min(100, max(0, state.needs[kind])) / 100)))
                        }
                    }
                    .frame(height: 6)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(Mew.card, in: Capsule())
                .shadow(color: Mew.shadow, radius: 6, x: 0, y: 3)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(kind.title): \(Int(state.needs[kind])) из 100")
            }
        }
    }

    private func needColor(_ kind: NeedKind) -> Color {
        switch kind {
        case .energy: return Mew.orange
        case .satiety: return Color(hex: "F2A33D")
        case .boredom: return Color(hex: "9B7EDE")
        case .affection: return Mew.pink
        }
    }

    // MARK: Actions

    private var actionRow: some View {
        HStack(spacing: 10) {
            HomeAction(title: "Погладить", icon: "hand.tap.fill") { engine.pet() }
            HomeAction(title: "Покормить", icon: "fork.knife") { engine.feed() }
            HomeAction(title: "Поиграть", icon: "tennisball.fill") { engine.play() }
        }
    }

    // MARK: Tasks preview

    private var tasksCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "checklist")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Mew.orange)
                Text("Задачи")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(Mew.ink)
                Spacer()
                Text("\(state.tasks.filter { !$0.isDone }.count) задач")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Mew.muted)
            }

            let open = Array(engine.visibleTasks.filter { !$0.isDone }.prefix(3))
            if open.isEmpty {
                Text("Добавь задачу — и запусти фокус. Котик сядет работать рядом.")
                    .font(.system(size: 13))
                    .foregroundStyle(Mew.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(spacing: 8) {
                    ForEach(open) { task in
                        Button {
                            openTab(.tasks)
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: state.selectedTaskID == task.id ? "circle.inset.filled" : "circle")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Mew.orange.opacity(0.85))
                                Text(task.title)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(Mew.ink)
                                    .lineLimit(1)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Mew.bg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Button {
                openTab(.tasks)
            } label: {
                HStack(spacing: 6) {
                    Text("Все задачи")
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .bold))
                }
            }
            .buttonStyle(MewSoftButtonStyle(height: 40))
            .foregroundStyle(Mew.orange)
        }
        .mewCard(padding: 16)
    }
}

struct HomeAction: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle().fill(Mew.orangeSoft).frame(width: 42, height: 42)
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Mew.orange)
                }
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Mew.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Mew.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: Mew.shadow, radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}
