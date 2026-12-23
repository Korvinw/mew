import SwiftUI
import PetCore
import PetShared

struct HeartParticle: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let scale: CGFloat
}

/// Hero card: the scene, the living cat, his speech bubble and petting hearts.
struct RoomView: View {
    @Environment(PetEngine.self) private var engine
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hearts: [HeartParticle] = []

    var body: some View {
        GeometryReader { geo in
            let state = engine.state
            let catSize = min(geo.size.width * 0.50, 188)
            let catX = catCenterX(positionX: state.positionX, width: geo.size.width, catWidth: catSize)
            let catY = geo.size.height * 0.72
            let isWalking = state.activity == .walk && !state.isCarried && !reduceMotion
            let walkPhase = Int(engine.now.timeIntervalSince(state.activityStartedAt) / 0.24) % 2
            let bob: CGFloat = isWalking && walkPhase == 1 ? -3 : 0
            let bubbleX = min(max(catX, 100), geo.size.width - 100)
            let bubbleY = max(56, catY - catSize * 0.56 - 22)

            ZStack {
                RoomBackdrop(scene: state.scene)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()

                CatArtView(frame: engine.catFrame, look: state.look)
                    .frame(width: catSize, height: catSize)
                    .scaleEffect(x: state.facingRight ? 1 : -1, y: 1)
                    .offset(y: bob)
                    .shadow(color: .black.opacity(0.28), radius: 9, x: 0, y: 6)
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
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Mew.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 9)
        .frame(maxWidth: 190, alignment: .leading)
        .background(Mew.card.opacity(0.96), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.black.opacity(0.14), radius: 8, x: 0, y: 4)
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
            .foregroundStyle(Mew.pink)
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

// MARK: - Scene backdrop

struct RoomBackdrop: View {
    let scene: PetScene

    var body: some View {
        ZStack {
            scene.accent.opacity(0.35)
            if CatArt.has(scene.assetName) {
                Image(scene.assetName)
                    .resizable()
                    .scaledToFill()
            }
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.32), location: 0.0),
                    .init(color: .black.opacity(0.0), location: 0.34),
                    .init(color: .black.opacity(0.08), location: 0.70),
                    .init(color: .black.opacity(0.46), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}
