#if canImport(ActivityKit)
import Foundation
import ActivityKit
import WidgetKit
import PetCore

/// Starts, updates and ends the Live Activity to match the timer in the
/// snapshot. Safe to call on every snapshot change.
@MainActor
public enum LiveActivityManager {
    public static func sync(snapshot: PetSnapshot, petName: String) async {
        let defaults = AppGroup.sharedDefaults()
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        if let timer = snapshot.timer {
            let contentState = PetActivityAttributes.ContentState(
                frame: snapshot.frame,
                line: snapshot.line,
                timerKind: timer.kind,
                timerTitle: timer.title,
                taskTitle: timer.taskTitle,
                startedAt: timer.startedAt,
                endsAt: timer.endsAt,
                isPaused: timer.isPaused,
                pausedRemaining: timer.pausedRemaining,
                totalSeconds: timer.totalSeconds,
                look: snapshot.look
            )
            let content = ActivityContent(
                state: contentState,
                staleDate: timer.endsAt.addingTimeInterval(120)
            )
            let existing = Activity<PetActivityAttributes>.activities
            if let id = defaults.string(forKey: AppConfig.activityIDKey),
               let activity = existing.first(where: { $0.id == id }) {
                await activity.update(content)
            } else {
                for old in existing {
                    await old.end(nil, dismissalPolicy: .immediate)
                }
                do {
                    let activity = try Activity.request(
                        attributes: PetActivityAttributes(petName: petName),
                        content: content,
                        pushType: nil
                    )
                    defaults.set(activity.id, forKey: AppConfig.activityIDKey)
                } catch {
                    // Live Activities may be disabled or at the system limit.
                    // The in-app timer keeps working.
                }
            }
        } else {
            for activity in Activity<PetActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            defaults.removeObject(forKey: AppConfig.activityIDKey)
        }
    }
}

/// One call that refreshes widgets and the Live Activity together.
public enum PetSystemBridge {
    @MainActor
    public static func sync(snapshot: PetSnapshot, petName: String) async {
        WidgetCenter.shared.reloadAllTimelines()
        await LiveActivityManager.sync(snapshot: snapshot, petName: petName)
    }
}
#endif
