import SwiftUI
import PetShared

/// Warm cream-and-orange design system for the app.
enum Mew {
    static let bg = Color(hex: "FFF4E8")
    static let card = Color.white
    static let ink = Color(hex: "2E2218")
    static let muted = Color(hex: "9B8B7C")
    static let orange = Color(hex: "FF7A1A")
    static let orangeDeep = Color(hex: "F26412")
    static let orangeSoft = Color(hex: "FFE8D2")
    static let line = Color(hex: "F2E4D5")
    static let green = Color(hex: "55B36B")
    static let pink = Color(hex: "F25C7A")
    static let shadow = Color(hex: "9A4A12").opacity(0.10)
    static let orangeGradient = LinearGradient(
        colors: [Color(hex: "FF8A2A"), Color(hex: "F26412")],
        startPoint: .top,
        endPoint: .bottom
    )
}

extension View {
    func mewCard(radius: CGFloat = 26, padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(Mew.card, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: Mew.shadow, radius: 14, x: 0, y: 7)
    }
}

struct MewPrimaryButtonStyle: ButtonStyle {
    var height: CGFloat = 44

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(Mew.orangeGradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Mew.orange.opacity(0.35), radius: 8, x: 0, y: 5)
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct MewSoftButtonStyle: ButtonStyle {
    var height: CGFloat = 44

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundStyle(Mew.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(Mew.orangeSoft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Centered screen title used by the tab screens.
struct ScreenTitle: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 26, weight: .heavy, design: .rounded))
                .foregroundStyle(Mew.ink)
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Mew.muted)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }
}
