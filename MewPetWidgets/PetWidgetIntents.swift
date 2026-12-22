import AppIntents
import Foundation
import PetCore
import PetShared

// Intents used by widget buttons, Control Center controls, Control Center
// Live Activity buttons. The widget extension needs its own copy to run
// buttons without opening the app. Live Activity intents run in the app's
// process, so the app target has a matching copy with the same names.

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

/// Pair of Live Activity buttons. The system runs the app target's copy of
/// these intents in the app process; this copy is here so the Live Activity
/// view can reference them.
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
