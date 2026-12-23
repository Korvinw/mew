import WidgetKit
import Foundation
import PetCore
import PetShared

let petWidgetKind = "PetHomeWidget"

struct PetEntry: TimelineEntry {
    let date: Date
    let snapshot: PetSnapshot
}

struct PetTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PetEntry {
        PetEntry(date: Date(), snapshot: .preview)
    }

    func getSnapshot(in context: Context, completion: @escaping (PetEntry) -> Void) {
        let snapshot = PetRepository().loadSnapshot()
        completion(PetEntry(date: Date(), snapshot: context.isPreview ? .preview : snapshot))
    }

    /// The cat lives its own life in the widget too: the provider steps the same
    /// deterministic simulation forward and schedules an entry every few minutes,
    /// so the pose and winter games change without opening the app.
    func getTimeline(in context: Context, completion: @escaping (Timeline<PetEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        let repository = PetRepository()
        var state = repository.loadState(now: now)
        _ = PetSimulation.catchUp(&state, to: now, calendar: calendar)

        var entries: [PetEntry] = []
        var first = PetSimulation.makeSnapshot(from: state, at: now, calendar: calendar)
        first.updatedAt = now
        entries.append(PetEntry(date: now, snapshot: first))

        let step: TimeInterval = 240
        let count = 22
        var sim = state
        for index in 1...count {
            let date = now.addingTimeInterval(Double(index) * step)
            _ = PetSimulation.catchUp(&sim, to: date, calendar: calendar)
            var next = PetSimulation.makeSnapshot(from: sim, at: date, calendar: calendar)
            next.updatedAt = date
            entries.append(PetEntry(date: date, snapshot: next))
        }

        let reload = (entries.last?.date ?? now.addingTimeInterval(900)).addingTimeInterval(60)
        completion(Timeline(entries: entries, policy: .after(reload)))
    }
}
