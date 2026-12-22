import Foundation
import UserNotifications
import UIKit

/// Handles timer notifications: shows them even while the app is open and
/// handles the "Начать перерыв" action.
final class NotificationCoordinator: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationCoordinator()

    static let focusDoneCategory = "MEWPET_FOCUS_DONE"
    static let startBreakActionID = "MEWPET_START_BREAK"

    private override init() {
        super.init()
    }

    /// Call once at launch, before the app finishes launching.
    func register() {
        let startBreak = UNNotificationAction(
            identifier: Self.startBreakActionID,
            title: "Начать перерыв",
            options: []
        )
        let category = UNNotificationCategory(
            identifier: Self.focusDoneCategory,
            actions: [startBreak],
            intentIdentifiers: [],
            options: []
        )
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.setNotificationCategories([category])
    }

    /// Show the banner and play the sound even when the app is in the foreground.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    /// "Начать перерыв" on the "Фокус завершён" notification.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        guard response.actionIdentifier == Self.startBreakActionID else { return }
        await MainActor.run {
            PetEngine.shared.startBreakFromNotification()
        }
    }
}
