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

    func getTimeline(in context: Context, completion: @escaping (Timeline<PetEntry>) -> Void) {
        let now = Date()
        var snapshot = PetRepository().loadSnapshot(now: now)
        snapshot.updatedAt = now
        let entry = PetEntry(date: now, snapshot: snapshot)
        let next = Calendar.current.date(byAdding: .minute, value: 15, to: now) ?? now.addingTimeInterval(900)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}
