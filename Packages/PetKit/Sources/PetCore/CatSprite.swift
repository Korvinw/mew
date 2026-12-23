import Foundation

/// Palette and 16x16 pixel frames for the cat. The same data is rendered by
/// the app, the Home Screen widget and the Live Activity.
public enum CatPalette {
    public static let hex: [Character: String] = [
        "O": "3B2A20", // outline
        "B": "F4A259", // fur
        "S": "D87A2A", // stripes
        "W": "FFF3DC", // cream
        "P": "F08CA0", // pink
        "E": "2B1B12", // eyes
        "C": "E4573D", // collar
        "L": "B8C2D0", // laptop
        "T": "6FD3E8", // laptop screen
        "Y": "FFC84A", // bowl
        "D": "C98A52"  // food
    ]
}

public enum CatSprite {
    public static let size = 16

    public static func grid(for frame: CatFrame) -> [String] {
        switch frame {
        case .lounger, .tree, .gift, .snowflake, .garland, .snowball, .shake, .warmpaws,
             .lie1, .lie2, .stretch1, .stretch2, .skate1, .skate2:
            // The pixel sprite is kept for old Live Activity frames only.
            return grid(for: .sit)
        case .sit:
            return [
                "................",
                "...OO......OO...",
                "..OBBO....OBBO..",
                "..OBPBO..OBPBO..",
                "..OBBBBBBBBBBO..",
                ".OBBBSBBBSBBBBO.",
                ".OBBBBBBBBBBBBO.",
                ".OBEBBBBBBBEBBO.",
                ".OBEBBWPPWBBEBO.",
                ".OBBBBBWEEWBBBO.",
                "..OBBBWWWWWBBO..",
                "...OOCCCCCCOO...",
                "..OBBBBBBBBBBO..",
                "..OBBOBBBBOBBO..",
                "..OWWO.OOOO.OWWO",
                "..OOOO......OOOO"
            ]
        case .walk1:
            return [
                "................",
                "...OO......OO...",
                "..OBBO....OBBO..",
                "..OBPBO..OBPBO..",
                "..OBBBBBBBBBBO..",
                ".OBBBSBBBSBBBBO.",
                ".OBBBBBBBBBBBBO.",
                ".OBEBBBBBBBEBBO.",
                ".OBEBBWPPWBBEBO.",
                ".OBBBBBWEEWBBBO.",
                "..OBBBWWWWWBBO..",
                "...OOCCCCCCOO...",
                "..OBBBBBBBBBBO..",
                "..OBBOBBBBOBBO..",
                "..OWWO.OOOO.OWWO",
                "..OOOO......OOOO"
            ]
        case .walk2:
            return [
                "................",
                "...OO......OO...",
                "..OBBO....OBBO..",
                "..OBPBO..OBPBO..",
                "..OBBBBBBBBBBO..",
                ".OBBBSBBBSBBBBO.",
                ".OBBBBBBBBBBBBO.",
                ".OBEBBBBBBBEBBO.",
                ".OBEBBWPPWBBEBO.",
                ".OBBBBBWEEWBBBO.",
                "..OBBBWWWWWBBO..",
                "...OOCCCCCCOO...",
                "..OBBBBBBBBBBO..",
                "..OBBOBBBBOBBO..",
                ".OWWO.OOOO.OWWO.",
                ".OOOO......OOOO."
            ]
        case .sleep:
            return [
                "................",
                "................",
                "................",
                "...OO......OO...",
                "..OBBO....OBBO..",
                "..OBPBO..OBPBO..",
                "..OBBBBBBBBBBO..",
                ".OBBBSBBBSBBBBO.",
                ".OBBBBBBBBBBBBO.",
                ".OBBEEBBBBEEBBO.",
                ".OBBBBWPPWBBBBO.",
                ".OBBBBWWWWWBBBO.",
                "..OBBBBBBBBBBO..",
                ".OOBBBBBBBBBBOO.",
                ".OBBSBBBBBBSSBO.",
                "..OOOOOOOOOOOO.."
            ]
        case .work:
            return [
                "................",
                "...OO......OO...",
                "..OBBO....OBBO..",
                "..OBPBO..OBPBO..",
                "..OBBBBBBBBBBO..",
                ".OBBBSBBBSBBBBO.",
                ".OBBBBBBBBBBBBO.",
                ".OBEBBBBBBBEBBO.",
                ".OBEBBWPPWBBEBO.",
                ".OBBBBBWEEWBBBO.",
                "..OBBBWWWWWBBO..",
                "..OOOOOOOOOOOO..",
                ".OLLLLLLLLLLLLO.",
                ".OLLLLLTTLLLLLO.",
                ".OLLLLLTTLLLLLO.",
                ".OOOOOOOOOOOOOO."
            ]
        case .play:
            return [
                "................",
                "...OO......OO...",
                "..OBBO....OBBO..",
                "..OBPBO..OBPBO..",
                "..OBBBBBBBBBBO..",
                ".OBBBSBBBSBBBBO.",
                ".OBBBBBBBBBBBBO.",
                "OBOEBBBBBBBEBBOB",
                "OBOEBBWPPWBBEBOB",
                "OWOBBBBWEEWBBBOB",
                ".OOOBBWWWWWBBOO.",
                "...OOCCCCCCOO...",
                "..OBBBBBBBBBBO..",
                "..OBBOBBBBOBBO..",
                "..OWWO.OOOO.OWWO",
                "..OOOO......OOOO"
            ]
        case .eat:
            return [
                "................",
                "................",
                "................",
                "...OO......OO...",
                "..OBBO....OBBO..",
                "..OBPBO..OBPBO..",
                "..OBBBBBBBBBBO..",
                ".OBBBSBBBSBBBBO.",
                ".OBEBBBBBBBEBBO.",
                ".OBEBBWPPWBBEBO.",
                "..OBBBBWEEWBBBO.",
                "...OBBBWWWWWBO..",
                "...OOOOOOOOOO...",
                "..OYYDDDDDDYYO..",
                ".OYYYYYYYYYYYYO.",
                "..OOOOOOOOOOOO.."
            ]
        }
    }
}
