import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
import PetCore

/// Names and layer stacking for the 3D cat renders stored in `Art/Assets.xcassets`.
public enum CatArt {
    public static func pose(_ frame: CatFrame) -> String {
        switch frame {
        case .sit: return "sit"
        case .walk1, .walk2: return "walk"
        case .sleep: return "sleep"
        case .work: return "work"
        case .play: return "play"
        case .eat: return "eat"
        case .lounger: return "lounger"
        case .tree: return "tree"
        case .gift: return "gift"
        case .snowflake: return "snowflake"
        case .garland: return "garland"
        case .snowball: return "snowball"
        case .shake: return "shake"
        case .warmpaws: return "warmpaws"
        case .lie1: return "lie1"
        case .lie2: return "lie2"
        case .stretch1: return "stretch1"
        case .stretch2: return "stretch2"
        case .skate1: return "skate1"
        case .skate2: return "skate2"
        }
    }

    public static func pose(rawFrame: String) -> String {
        pose(CatFrame(rawValue: rawFrame) ?? .sit)
    }

    /// True when the asset catalog of the current bundle has this image.
    public static func has(_ name: String) -> Bool {
        #if canImport(UIKit)
        return UIImage(named: name) != nil
        #else
        return false
        #endif
    }
}

public extension PetScene {
    var assetName: String { "bg_" + rawValue }

    /// Accent colour for chips, numbers and progress bars.
    var accent: Color {
        switch self {
        case .cozy: return Color(hex: "FFB45C")
        case .winter: return Color(hex: "8FD3FF")
        case .newyear: return Color(hex: "FFD166")
        case .city: return Color(hex: "B79CFF")
        case .meadow: return Color(hex: "A6E27C")
        case .beach: return Color(hex: "FF9E7A")
        case .autumn: return Color(hex: "FFA94D")
        case .rain: return Color(hex: "8FB8FF")
        case .tent: return Color(hex: "FFC46B")
        case .snow: return Color(hex: "CFE6FF")
        }
    }
}

/// Layered 3D render of the cat: tinted fur, face, clothes, hat, glasses, props.
public struct CatArtView: View {
    public let pose: String
    public let look: CatLook

    public init(pose: String, look: CatLook) {
        self.pose = pose
        self.look = look
    }

    public init(frame: CatFrame, look: CatLook) {
        self.pose = CatArt.pose(frame)
        self.look = look
    }

    public var body: some View {
        ZStack {
            layer("cat_propback_\(pose)")
            tinted("cat_base_\(pose)", Color(hex: look.coat.furHex))
            tinted("cat_stripe_\(pose)", Color(hex: look.coat.stripeHex), opacity: 0.58)
            layer("cat_detail_\(pose)")
            if look.outfit != .none {
                layer("cat_outfit_\(look.outfit.rawValue)_\(pose)")
            }
            if look.gender == .girl && CatArt.has("cat_lash_\(pose)") {
                layer("cat_lash_\(pose)")
            }
            if look.headwear != .none {
                layer("cat_hat_\(look.headwear.rawValue)_\(pose)")
            }
            if look.eyewear != .none {
                layer("cat_glasses_\(look.eyewear.rawValue)_\(pose)")
            }
            layer("cat_propfront_\(pose)")
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func layer(_ name: String) -> some View {
        if CatArt.has(name) {
            Image(name)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
        }
    }

    @ViewBuilder
    private func tinted(_ name: String, _ tint: Color, opacity: Double = 1) -> some View {
        if CatArt.has(name) {
            Image(name)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .colorMultiply(tint)
                .opacity(opacity)
        }
    }
}
