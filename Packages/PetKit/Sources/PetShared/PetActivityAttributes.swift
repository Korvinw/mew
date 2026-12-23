#if canImport(ActivityKit)
import Foundation
import ActivityKit
import PetCore

/// Data for the Live Activity: focus or break timer next to the cat.
public struct PetActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var frame: String
        public var line: String
        public var timerKind: String
        public var timerTitle: String
        public var taskTitle: String?
        public var startedAt: Date
        public var endsAt: Date
        public var isPaused: Bool
        public var pausedRemaining: TimeInterval?
        public var totalSeconds: TimeInterval
        public var look: CatLook

        public init(
            frame: String,
            line: String,
            timerKind: String,
            timerTitle: String,
            taskTitle: String?,
            startedAt: Date,
            endsAt: Date,
            isPaused: Bool,
            pausedRemaining: TimeInterval?,
            totalSeconds: TimeInterval,
            look: CatLook = .standard
        ) {
            self.frame = frame
            self.line = line
            self.timerKind = timerKind
            self.timerTitle = timerTitle
            self.taskTitle = taskTitle
            self.startedAt = startedAt
            self.endsAt = endsAt
            self.isPaused = isPaused
            self.pausedRemaining = pausedRemaining
            self.totalSeconds = totalSeconds
            self.look = look
        }

        public var timerRange: ClosedRange<Date> {
            let end = max(endsAt, startedAt.addingTimeInterval(1))
            return startedAt...end
        }
    }

    public var petName: String

    public init(petName: String) {
        self.petName = petName
    }
}
#endif
