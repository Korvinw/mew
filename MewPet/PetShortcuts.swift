import AppIntents
import PetShared

/// Phrases for Siri and the Shortcuts app.
struct PetShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartFocusIntent(),
            phrases: [
                "Запусти фокус в \(.applicationName)",
                "Начни помодоро с \(.applicationName)"
            ],
            shortTitle: "Фокус с котиком",
            systemImageName: "timer"
        )
        AppShortcut(
            intent: StartBreakIntent(),
            phrases: [
                "Сделай перерыв с \(.applicationName)",
                "Начни перерыв в \(.applicationName)"
            ],
            shortTitle: "Перерыв с котиком",
            systemImageName: "cup.and.saucer.fill"
        )
        AppShortcut(
            intent: PetCatIntent(),
            phrases: [
                "Погладь котика в \(.applicationName)"
            ],
            shortTitle: "Погладить котика",
            systemImageName: "hand.tap.fill"
        )
        AppShortcut(
            intent: FeedPetIntent(),
            phrases: [
                "Покорми котика в \(.applicationName)"
            ],
            shortTitle: "Покормить котика",
            systemImageName: "fork.knife"
        )
    }
}
