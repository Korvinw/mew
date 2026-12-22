import SwiftUI
import Foundation
import PetCore

// MARK: - Colors

public extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        _ = Scanner(string: cleaned).scanHexInt64(&value)
        let red: Double
        let green: Double
        let blue: Double
        let alpha: Double
        if cleaned.count == 8 {
            red = Double((value >> 24) & 0xFF) / 255
            green = Double((value >> 16) & 0xFF) / 255
            blue = Double((value >> 8) & 0xFF) / 255
            alpha = Double(value & 0xFF) / 255
        } else {
            red = Double((value >> 16) & 0xFF) / 255
            green = Double((value >> 8) & 0xFF) / 255
            blue = Double(value & 0xFF) / 255
            alpha = 1
        }
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

public enum AppTheme {
    public static let background = Color(hex: "FFF6E6")
    public static let card = Color(hex: "FFFFFF")
    public static let ink = Color(hex: "3B2A20")
    public static let accent = Color(hex: "F28C3A")
    public static let accentSoft = Color(hex: "FFE3C2")
    public static let pink = Color(hex: "F0567A")
    public static let green = Color(hex: "5FB878")
    public static let muted = Color(hex: "8A7A6A")
    public static let wallTop = Color(hex: "FFF6E6")
    public static let wallBottom = Color(hex: "FFE4C4")
    public static let floorTop = Color(hex: "E8B77D")
    public static let floorBottom = Color(hex: "D69A58")
    public static let rug = Color(hex: "F3C9A0")
}

// MARK: - Pixel cat

/// Draws a pixel cat frame with SwiftUI Canvas. Works in the app, widgets and
/// Live Activities and needs no image assets.
public struct PixelCatView: View {
    public let frame: CatFrame
    public let showsSleepZ: Bool

    public init(frame: CatFrame, showsSleepZ: Bool = true) {
        self.frame = frame
        self.showsSleepZ = showsSleepZ
    }

    public var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let pixel = side / CGFloat(CatSprite.size)
            let originX = (size.width - side) / 2
            let originY = (size.height - side) / 2
            let grid = CatSprite.grid(for: frame)
            for (row, line) in grid.enumerated() {
                for (col, character) in line.enumerated() {
                    guard let hex = CatPalette.hex[character] else { continue }
                    let rect = CGRect(
                        x: originX + CGFloat(col) * pixel,
                        y: originY + CGFloat(row) * pixel,
                        width: pixel + 0.5,
                        height: pixel + 0.5
                    )
                    context.fill(Path(rect), with: .color(Color(hex: hex)))
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .overlay {
            if showsSleepZ && frame == .sleep {
                GeometryReader { geo in
                    let side = min(geo.size.width, geo.size.height)
                    let pixel = side / CGFloat(CatSprite.size)
                    Text("z")
                        .font(.system(size: max(6, pixel * 2.0), weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(hex: "6C7A9C"))
                        .position(x: geo.size.width * 0.80, y: geo.size.height * 0.18)
                    Text("Z")
                        .font(.system(size: max(8, pixel * 2.6), weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(hex: "6C7A9C"))
                        .position(x: geo.size.width * 0.93, y: geo.size.height * 0.08)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
