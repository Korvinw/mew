import SwiftUI
import PetCore
import PetShared

struct ShowcaseActivity: Identifiable {
    let id: String
    let title: String
    let pose: String
    let activity: PetActivity
    let isWinter: Bool

    static let all: [ShowcaseActivity] = [
        ShowcaseActivity(id: "sit", title: "Сидит рядом", pose: "sit", activity: .sit, isWinter: false),
        ShowcaseActivity(id: "walk", title: "Гуляет по комнате", pose: "walk", activity: .walk, isWinter: false),
        ShowcaseActivity(id: "sleep", title: "Спит", pose: "sleep", activity: .sleep, isWinter: false),
        ShowcaseActivity(id: "work", title: "Работает по помодоро", pose: "work", activity: .work, isWinter: false),
        ShowcaseActivity(id: "play", title: "Играет с клубочком", pose: "play", activity: .play, isWinter: false),
        ShowcaseActivity(id: "eat", title: "Кушает", pose: "eat", activity: .eat, isWinter: false),
        ShowcaseActivity(id: "lounger", title: "Отдыхает на лежанке", pose: "lounger", activity: .lounger, isWinter: false),
        ShowcaseActivity(id: "lie", title: "Лежит, отдыхает", pose: "lie1", activity: .lie, isWinter: false),
        ShowcaseActivity(id: "stretch", title: "Потягивается", pose: "stretch1", activity: .stretch, isWinter: false),
        ShowcaseActivity(id: "skate", title: "Едет на скейте", pose: "skate1", activity: .skate, isWinter: false),
        ShowcaseActivity(id: "tree", title: "Наряжает ёлку", pose: "tree", activity: .decorateTree, isWinter: true),
        ShowcaseActivity(id: "gift", title: "Готовит подарки", pose: "gift", activity: .gift, isWinter: true),
        ShowcaseActivity(id: "snowflake", title: "Ловит снежинки", pose: "snowflake", activity: .catchSnow, isWinter: true),
        ShowcaseActivity(id: "garland", title: "Вешает гирлянду", pose: "garland", activity: .garland, isWinter: true),
        ShowcaseActivity(id: "snowball", title: "Кидается снежком", pose: "snowball", activity: .snowball, isWinter: true),
        ShowcaseActivity(id: "shake", title: "Стряхивает снег с головы", pose: "shake", activity: .shakeSnow, isWinter: true),
        ShowcaseActivity(id: "warmpaws", title: "Греет лапки", pose: "warmpaws", activity: .warmPaws, isWinter: true)
    ]
}

struct ActivitiesScreen: View {
    @Environment(PetEngine.self) private var engine

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                ScreenTitle(title: "Активности", subtitle: "Что умеет \(engine.state.petName). Нажми на карточку — и котик займётся этим делом.")
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(ShowcaseActivity.all) { item in
                        Button {
                            engine.playActivity(item.activity)
                        } label: {
                            ActivityShowcaseTile(
                                item: item,
                                look: engine.state.look,
                                scene: engine.state.scene,
                                isCurrent: engine.state.activity == item.activity
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(item.title)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 120)
        }
    }
}

struct ActivityShowcaseTile: View {
    let item: ShowcaseActivity
    let look: CatLook
    let scene: PetScene
    let isCurrent: Bool

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [scene.accent.opacity(0.38), Mew.orangeSoft.opacity(0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                CatArtView(pose: item.pose, look: look)
                    .frame(width: 82, height: 82)
                    .shadow(color: .black.opacity(0.12), radius: 5, x: 0, y: 3)
            }
            .frame(height: 98)
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(isCurrent ? Mew.orange : Color.white.opacity(0.9), lineWidth: isCurrent ? 2.5 : 1)
            )
            .overlay(alignment: .topTrailing) {
                if item.isWinter {
                    Image(systemName: "snowflake")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Color(hex: "4E9BD6"))
                        .frame(width: 22, height: 22)
                        .background(Color.white.opacity(0.88), in: Circle())
                        .padding(6)
                }
            }
            Text(item.title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Mew.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(minHeight: 28, alignment: .top)
        }
    }
}
