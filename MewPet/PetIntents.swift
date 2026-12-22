import AppIntents
import Foundation
import PetCore
import PetShared

// App Intents live in the app target so Siri and Shortcuts discover them
// (see PetShortcuts.swift). The widget extension has its own copy of the
// intents used by widget buttons and controls.

struct PetCatIntent: AppIntent {
    static let title: LocalizedStringResource = "Погладить котика"
    static let description = IntentDescription("Котик получает ласку и становится добрее.")
    static let openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        await PetActions.run { state, now in
            _ = PetSimulation.petCat(&state, now: now)
        }
        return .result()
    }
}

struct FeedPetIntent: AppIntent {
    static let title: LocalizedStringResource = "Покормить котика"
    static let description = IntentDescription("Котик ест и восстанавливает сытость.")
    static let openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        await PetActions.run { state, now in
            _ = PetSimulation.feed(&state, now: now)
        }
        return .result()
    }
}

struct PlayWithPetIntent: AppIntent {
    static let title: LocalizedStringResource = "Поиграть с котиком"
    static let description = IntentDescription("Котик играет и меньше скучает.")
    static let openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        await PetActions.run { state, now in
            _ = PetSimulation.playWithCat(&state, now: now)
        }
        return .result()
    }
}

struct StartFocusIntent: AppIntent {
    static let title: LocalizedStringResource = "Запустить фокус с котиком"
    static let description = IntentDescription("Запускает таймер фокуса. Котик работает вместе с вами.")
    static let openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        await PetActions.run { state, now in
            guard state.timer == nil else { return }
            _ = PetSimulation.startFocus(
                &state,
                minutes: state.focusMinutes,
                taskID: state.selectedTaskID,
                taskTitle: nil,
                now: now
            )
        }
        return .result()
    }
}

struct StartBreakIntent: AppIntent {
    static let title: LocalizedStringResource = "Сделать перерыв с котиком"
    static let description = IntentDescription("Запускает короткий перерыв. Котик отдыхает рядом.")
    static let openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        await PetActions.run { state, now in
            guard state.timer == nil else { return }
            _ = PetSimulation.startBreak(&state, minutes: state.breakMinutes, now: now)
        }
        return .result()
    }
}

struct StopFocusIntent: AppIntent {
    static let title: LocalizedStringResource = "Остановить таймер"
    static let description = IntentDescription("Останавливает текущий таймер фокуса или перерыва.")
    static let openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        await PetActions.run { state, now in
            _ = PetSimulation.stopTimer(&state, now: now)
        }
        return .result()
    }
}

// MARK: - Live Activity buttons
// The system runs Live Activity intents in the app's process. The widget
// extension has matching types with the same names for its Live Activity UI.

struct TogglePauseLiveIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Пауза таймера"
    static let openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        await PetActions.run { state, now in
            _ = PetSimulation.togglePause(&state, now: now)
        }
        return .result()
    }
}

struct StopTimerLiveIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Завершить таймер"
    static let openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        await PetActions.run { state, now in
            _ = PetSimulation.stopTimer(&state, now: now)
        }
        return .result()
    }
}
