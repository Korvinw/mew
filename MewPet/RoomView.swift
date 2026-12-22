import SwiftUI
import PetCore
import PetShared

struct HeartParticle: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let scale: CGFloat
}

struct RoomView: View {
    @Environment(PetEngine.self) private var engine
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hearts: [HeartParticle] = []

    var body: some View {
        GeometryReader { geo in
            let state = engine.state
            let catSize = min(geo.size.width * 0.40, 150)
            let floorTop = geo.size.height * 0.58
            let floorHeight = geo.size.height - floorTop
            let catX = catCenterX(positionX: state.positionX, width: geo.size.width, catWidth: catSize)
            let catY = floorTop + floorHeight * 0.44
            let isWalking = state.activity == .walk && !state.isCarried && !reduceMotion
            let walkPhase = Int(engine.now.timeIntervalSince(state.activityStartedAt) / 0.22) % 2
            let bob: CGFloat = isWalking && walkPhase == 1 ? -3 : 0
            let bubbleX = min(max(catX, 92), geo.size.width - 92)
            let bubbleY = max(54, catY - catSize * 0.52 - 30)

            ZStack {
                RoomBackdrop()

                PixelCatView(frame: engine.catFrame)
                    .frame(width: catSize, height: catSize)
                    .scaleEffect(x: state.facingRight ? 1 : -1, y: 1)
                    .offset(y: bob)
                    .contentShape(Rectangle())
                    .position(x: catX, y: catY)
                    .onTapGesture {
                        engine.pet()
                        spawnHearts(atX: catX, y: catY - catSize * 0.3)
                    }
                    .gesture(
                        DragGesture(minimumDistance: 6, coordinateSpace: .named("room"))
                            .onChanged { value in
                                if !engine.state.isCarried {
                                    engine.beginDrag()
                                }
                                engine.drag(toX: Double(value.location.x / max(1, geo.size.width)))
                            }
                            .onEnded { _ in
                                engine.endDrag()
                            }
                    )
                    .accessibilityLabel("\(state.petName), \(engine.mood.title)")
                    .accessibilityHint("Нажми, чтобы погладить. Можно перетащить по комнате.")
                    .accessibilityAddTraits(.isButton)

                SpeechBubble(text: state.line, mood: engine.mood)
                    .position(x: bubbleX, y: bubbleY)

                ForEach(hearts) { heart in
                    FloatingHeart(heart: heart)
                }

                VStack {
                    HStack {
                        NeedsStrip(needs: state.needs)
                        Spacer()
                    }
                    Spacer()
                }
                .padding(12)
            }
            .coordinateSpace(name: "room")
        }
    }

    private func catCenterX(positionX: Double, width: CGFloat, catWidth: CGFloat) -> CGFloat {
        let margin = catWidth * 0.42
        let usable = max(1, width - margin * 2)
        return margin + CGFloat(min(max(positionX, 0), 1)) * usable
    }

    private func spawnHearts(atX x: CGFloat, y: CGFloat) {
        let newHearts = (0..<3).map { index in
            HeartParticle(
                x: x + CGFloat(index - 1) * 18 + CGFloat.random(in: -4...4),
                y: y + CGFloat.random(in: -6...6),
                scale: CGFloat.random(in: 0.8...1.2)
            )
        }
        hearts.append(contentsOf: newHearts)
        let ids = newHearts.map(\.id)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 950_000_000)
            hearts.removeAll { ids.contains($0.id) }
        }
    }
}

// MARK: - Speech bubble

struct SpeechBubble: View {
    let text: String
    let mood: Mood

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            Text(mood.emoji)
                .font(.subheadline)
            Text(text)
                .font(.footnote.weight(.medium))
                .foregroundStyle(AppTheme.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: 184, alignment: .leading)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.ink.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
        .animation(.easeInOut(duration: 0.2), value: text)
    }
}

// MARK: - Floating hearts

struct FloatingHeart: View {
    let heart: HeartParticle
    @State private var lifted = false

    var body: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 18 * heart.scale, weight: .bold))
            .foregroundStyle(AppTheme.pink)
            .position(x: heart.x, y: heart.y)
            .offset(y: lifted ? -62 : 0)
            .opacity(lifted ? 0 : 1)
            .scaleEffect(lifted ? 1.25 : 0.8)
            .onAppear {
                withAnimation(.easeOut(duration: 0.9)) {
                    lifted = true
                }
            }
            .allowsHitTesting(false)
    }
}

// MARK: - Room background

struct RoomBackdrop: View {
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let floorHeight = height * 0.42

            ZStack(alignment: .bottom) {
                LinearGradient(colors: [AppTheme.wallTop, AppTheme.wallBottom], startPoint: .top, endPoint: .bottom)
                    .frame(width: width, height: height)

                windowView
                    .frame(width: 116, height: 112)
                    .frame(width: width, height: height, alignment: .topTrailing)
                    .offset(x: -28, y: 36)

                ZStack {
                    LinearGradient(colors: [AppTheme.floorTop, AppTheme.floorBottom], startPoint: .top, endPoint: .bottom)
                    Ellipse()
                        .fill(AppTheme.rug)
                        .frame(width: width * 0.62, height: floorHeight * 0.42)
                        .offset(y: floorHeight * 0.06)
                    Ellipse()
                        .stroke(AppTheme.ink.opacity(0.08), lineWidth: 2)
                        .frame(width: width * 0.62, height: floorHeight * 0.42)
                        .offset(y: floorHeight * 0.06)
                }
                .frame(width: width, height: floorHeight)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color(hex: "C98A52"))
                        .frame(height: 5)
                }
            }
            .frame(width: width, height: height, alignment: .bottom)
        }
        .clipped()
    }

    private var windowView: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "BFE6FF"), Color(hex: "EAF8FF")], startPoint: .top, endPoint: .bottom)
            Circle()
                .fill(Color(hex: "FFE08A"))
                .frame(width: 34, height: 34)
                .offset(x: 22, y: -24)
            Capsule()
                .fill(Color.white.opacity(0.85))
                .frame(width: 46, height: 14)
                .offset(x: -18, y: 6)
            Capsule()
                .fill(Color.white.opacity(0.7))
                .frame(width: 30, height: 10)
                .offset(x: -4, y: 16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color(hex: "C98A52"), lineWidth: 5)
        )
    }
}

// MARK: - Needs strip

struct NeedsStrip: View {
    let needs: Needs

    var body: some View {
        HStack(spacing: 10) {
            ForEach(NeedKind.allCases, id: \.self) { kind in
                VStack(spacing: 3) {
                    Image(systemName: kind.icon)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(color(for: kind))
                        .frame(height: 12)
                    ProgressView(value: min(100, max(0, needs[kind])), total: 100)
                        .progressViewStyle(.linear)
                        .tint(color(for: kind))
                        .frame(width: 40)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(kind.title): \(Int(needs[kind])) из 100")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.6), lineWidth: 1)
        )
    }

    private func color(for kind: NeedKind) -> Color {
        switch kind {
        case .energy: return Color(hex: "F2B33D")
        case .satiety: return Color(hex: "F28C3A")
        case .boredom: return Color(hex: "9B7EDE")
        case .affection: return AppTheme.pink
        }
    }
}

// MARK: - Action bar

struct ActionBar: View {
    @Environment(PetEngine.self) private var engine

    var body: some View {
        HStack(spacing: 10) {
            ActionButton(title: "Погладить", icon: "hand.tap.fill") {
                engine.pet()
            }
            ActionButton(title: "Покормить", icon: "fork.knife") {
                engine.feed()
            }
            ActionButton(title: "Поиграть", icon: "tennisball.fill") {
                engine.play()
            }
        }
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppTheme.accent)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppTheme.ink.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}
