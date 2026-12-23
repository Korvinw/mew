import SwiftUI
import PetCore
import PetShared

enum WardrobeSection: String, CaseIterable, Identifiable {
    case outfit, coat, accessories, scene

    var id: String { rawValue }

    var title: String {
        switch self {
        case .outfit: return "Образ"
        case .coat: return "Цвет"
        case .accessories: return "Аксессуары"
        case .scene: return "Фон"
        }
    }

    var icon: String {
        switch self {
        case .outfit: return "tshirt.fill"
        case .coat: return "paintpalette.fill"
        case .accessories: return "eyeglasses"
        case .scene: return "photo.fill"
        }
    }
}

struct WardrobeScreen: View {
    @Environment(PetEngine.self) private var engine
    @State private var section: WardrobeSection = .outfit

    private let three = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]
    private let two = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    private var look: CatLook { engine.state.look }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                ScreenTitle(title: "Кастомизация")
                previewCard
                sectionChips
                sectionContent
                genderPicker
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 120)
        }
    }

    // MARK: - Big preview

    private var previewCard: some View {
        ZStack {
            LinearGradient(colors: previewColors, startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle()
                .fill(Color.white.opacity(0.38))
                .frame(width: 220, height: 220)
                .offset(x: 96, y: -112)
            Circle()
                .fill(Color.white.opacity(0.28))
                .frame(width: 150, height: 150)
                .offset(x: -110, y: 108)
            CatArtView(pose: "sit", look: look)
                .frame(width: 232, height: 232)
                .shadow(color: .black.opacity(0.14), radius: 12, x: 0, y: 8)
                .animation(.easeInOut(duration: 0.2), value: look)
            HStack {
                arrowButton(icon: "chevron.left", label: "Предыдущий окрас") { cycleCoat(-1) }
                Spacer()
                arrowButton(icon: "chevron.right", label: "Следующий окрас") { cycleCoat(1) }
            }
            .padding(.horizontal, 12)
        }
        .frame(height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: Mew.shadow, radius: 16, x: 0, y: 8)
    }

    private var previewColors: [Color] {
        switch engine.state.scene {
        case .cozy: return [Color(hex: "FFE6CF"), Color(hex: "FFF8F0")]
        case .winter, .snow: return [Color(hex: "D9ECFF"), Color(hex: "F5FAFF")]
        case .newyear: return [Color(hex: "FFE3D6"), Color(hex: "FFF8F0")]
        case .city, .tent: return [Color(hex: "E4DCFF"), Color(hex: "F7F4FF")]
        case .meadow: return [Color(hex: "DDF4D0"), Color(hex: "F8FDF3")]
        case .beach: return [Color(hex: "FFE0D0"), Color(hex: "FFF6F0")]
        case .autumn: return [Color(hex: "FFE6C7"), Color(hex: "FFF9F0")]
        case .rain: return [Color(hex: "DCE7F7"), Color(hex: "F6FAFF")]
        }
    }

    private func arrowButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Mew.ink.opacity(0.7))
                .frame(width: 38, height: 38)
                .background(Color.white.opacity(0.88), in: Circle())
                .shadow(color: Mew.shadow, radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func cycleCoat(_ delta: Int) {
        let all = CatCoat.allCases
        guard let index = all.firstIndex(of: look.coat) else { return }
        let next = all[(index + delta + all.count) % all.count]
        engine.setCoat(next)
    }

    // MARK: - Section chips

    private var sectionChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(WardrobeSection.allCases) { item in
                    Button {
                        section = item
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: item.icon)
                                .font(.system(size: 11, weight: .bold))
                            Text(item.title)
                                .font(.system(size: 12.5, weight: .semibold))
                                .lineLimit(1)
                        }
                        .foregroundStyle(section == item ? Color.white : Mew.ink.opacity(0.72))
                        .padding(.horizontal, 13)
                        .frame(height: 38)
                        .background(
                            section == item
                                ? AnyShapeStyle(Mew.orangeGradient)
                                : AnyShapeStyle(Color.white),
                            in: Capsule()
                        )
                        .shadow(color: Mew.shadow, radius: 6, x: 0, y: 3)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.title)
                    .accessibilityAddTraits(section == item ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
    }

    // MARK: - Section content

    @ViewBuilder
    private var sectionContent: some View {
        switch section {
        case .outfit:
            LazyVGrid(columns: three, spacing: 12) {
                ForEach(CatOutfit.allCases, id: \.self) { outfit in
                    lookTile(
                        title: outfit.title,
                        selected: look.outfit == outfit,
                        candidate: miniLook { $0.outfit = outfit }
                    ) {
                        engine.setOutfit(outfit)
                    }
                }
            }
        case .coat:
            LazyVGrid(columns: three, spacing: 12) {
                ForEach(CatCoat.allCases, id: \.self) { coat in
                    lookTile(
                        title: coat.title,
                        selected: look.coat == coat,
                        candidate: miniLook { $0.coat = coat }
                    ) {
                        engine.setCoat(coat)
                    }
                }
            }
        case .accessories:
            VStack(alignment: .leading, spacing: 14) {
                Text("Головные уборы")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Mew.ink)
                    .padding(.horizontal, 4)
                LazyVGrid(columns: three, spacing: 12) {
                    ForEach(CatHeadwear.allCases, id: \.self) { item in
                        lookTile(
                            title: item.title,
                            selected: look.headwear == item,
                            candidate: miniLook { $0.headwear = item }
                        ) {
                            engine.setHeadwear(item)
                        }
                    }
                }
                Text("Очки")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Mew.ink)
                    .padding(.horizontal, 4)
                LazyVGrid(columns: three, spacing: 12) {
                    ForEach(CatEyewear.allCases, id: \.self) { item in
                        lookTile(
                            title: item.title,
                            selected: look.eyewear == item,
                            candidate: miniLook { $0.eyewear = item }
                        ) {
                            engine.setEyewear(item)
                        }
                    }
                }
            }
        case .scene:
            LazyVGrid(columns: two, spacing: 12) {
                ForEach(PetScene.allCases, id: \.self) { scene in
                    sceneTile(scene)
                }
            }
        }
    }

    private func miniLook(_ change: (inout CatLook) -> Void) -> CatLook {
        var candidate = look
        change(&candidate)
        return candidate
    }

    private func lookTile(
        title: String,
        selected: Bool,
        candidate: CatLook,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [previewColors[0].opacity(0.8), Color.white],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    CatArtView(pose: "sit", look: candidate)
                        .frame(width: 78, height: 78)
                }
                .frame(height: 88)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(selected ? Mew.orange : Color.white, lineWidth: selected ? 2.5 : 1)
                )
                .overlay(alignment: .topTrailing) {
                    if selected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9, weight: .heavy))
                            .foregroundStyle(.white)
                            .frame(width: 20, height: 20)
                            .background(Mew.orange, in: Circle())
                            .padding(6)
                    }
                }
                .shadow(color: Mew.shadow, radius: 8, x: 0, y: 4)
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Mew.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func sceneTile(_ scene: PetScene) -> some View {
        let selected = engine.state.scene == scene
        return Button {
            engine.setScene(scene)
        } label: {
            ZStack(alignment: .bottomLeading) {
                if CatArt.has(scene.assetName) {
                    Image(scene.assetName)
                        .resizable()
                        .scaledToFill()
                } else {
                    scene.accent.opacity(0.4)
                }
                LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .center, endPoint: .bottom)
                Text(scene.title)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 7)
            }
            .frame(height: 104)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(selected ? Mew.orange : Color.white, lineWidth: selected ? 3 : 1)
            )
            .overlay(alignment: .topTrailing) {
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(Mew.orange, in: Circle())
                        .padding(6)
                }
            }
            .shadow(color: Mew.shadow, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(scene.title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // MARK: - Gender

    private var genderPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Пол котика")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(Mew.ink)
            HStack(spacing: 10) {
                genderButton(.boy, icon: "male")
                genderButton(.girl, icon: "female")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .mewCard(radius: 24, padding: 14)
    }

    private func genderButton(_ gender: CatGender, icon: String) -> some View {
        let selected = look.gender == gender
        return Button {
            engine.setGender(gender)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .bold))
                Text(gender == .boy ? "Мальчик" : "Девочка")
                    .font(.system(size: 14, weight: .bold))
            }
            .foregroundStyle(selected ? Color.white : Mew.ink.opacity(0.75))
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                selected
                    ? AnyShapeStyle(Mew.orangeGradient)
                    : AnyShapeStyle(Mew.orangeSoft),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(gender == .boy ? "Мальчик" : "Девочка")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
