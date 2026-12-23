#if canImport(ActivityKit)
import Foundation
import PetCore

/// Shared entry point for App Intents (widget buttons, Siri, Shortcuts).
/// Loads the state, catches up on missed time, applies a change, saves, builds
/// a snapshot and refreshes widgets and the Live Activity.
public enum PetActions {
    @discardableResult
    public static func run(_ body: (inout PetState, Date) -> Void) async -> PetState {
        let now = Date()
        let repository = PetRepository()
        var state = repository.loadState(now: now)
        _ = PetSimulation.catchUp(&state, to: now)
        body(&state, now)
        repository.saveState(state)
        let snapshot = PetSimulation.makeSnapshot(from: state, at: now)
        repository.saveSnapshot(snapshot)
        await PetSystemBridge.sync(snapshot: snapshot, petName: state.petName)
        return state
    }
}
#endif
