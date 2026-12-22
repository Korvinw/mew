import Foundation

// MARK: - Needs

public enum NeedKind: String, Codable, CaseIterable, Sendable {
    case energy, satiety, boredom, affection

    public var title: String {
        switch self {
        case .energy: return "Энергия"
        case .satiety: return "Сытость"
        case .boredom: return "Скука"
        case .affection: return "Ласка"
        }
    }

    public var icon: String {
        switch self {
        case .energy: return "bolt.fill"
        case .satiety: return "fork.knife"
        case .boredom: return "wand.and.stars"
        case .affection: return "heart.fill"
        }
    }
}

public struct Needs: Codable, Equatable, Sendable {
    public var energy: Double
    public var satiety: Double
    public var boredom: Double
    public var affection: Double

    public init(energy: Double = 80, satiety: Double = 75, boredom: Double = 25, affection: Double = 60) {
        self.energy = energy
        self.satiety = satiety
        self.boredom = boredom
        self.affection = affection
    }

    public subscript(kind: NeedKind) -> Double {
        get {
            switch kind {
            case .energy: return energy
            case .satiety: return satiety
            case .boredom: return boredom
            case .affection: return affection
            }
        }
        set {
            let value = min(100, max(0, newValue))
            switch kind {
            case .energy: energy = value
            case .satiety: satiety = value
            case .boredom: boredom = value
            case .affection: affection = value
            }
        }
    }

    public mutating func clamp() {
        energy = min(100, max(0, energy))
        satiety = min(100, max(0, satiety))
        boredom = min(100, max(0, boredom))
        affection = min(100, max(0, affection))
    }
}

// MARK: - Mood and activity

public enum Mood: String, Codable, Sendable {
    case happy, calm, sleepy, hungry, bored

    public var title: String {
        switch self {
        case .happy: return "радуется"
        case .calm: return "спокоен"
        case .sleepy: return "сонный"
        case .hungry: return "голодный"
        case .bored: return "скучает"
        }
    }

    public var emoji: String {
        switch self {
        case .happy: return "😻"
        case .calm: return "😺"
        case .sleepy: return "😴"
        case .hungry: return "🍽️"
        case .bored: return "🥱"
        }
    }
}

public enum CatFrame: String, Codable, CaseIterable, Sendable {
    case sit, walk1, walk2, sleep, work, play, eat
}

public enum PetActivity: String, Codable, Sendable {
    case sit, walk, sleep, work, play, eat

    public var title: String {
        switch self {
        case .sit: return "сидит"
        case .walk: return "гуляет"
        case .sleep: return "спит"
        case .work: return "работает с тобой"
        case .play: return "играет"
        case .eat: return "кушает"
        }
    }

    public var frame: CatFrame {
        switch self {
        case .sit: return .sit
        case .walk: return .walk1
        case .sleep: return .sleep
        case .work: return .work
        case .play: return .play
        case .eat: return .eat
        }
    }
}

// MARK: - Focus timer

public enum TimerKind: String, Codable, Sendable {
    case focus, shortBreak

    public var title: String {
        self == .focus ? "Фокус" : "Перерыв"
    }
}

public struct FocusTimer: Codable, Equatable, Sendable {
    public var kind: TimerKind
    public var startedAt: Date
    public var endsAt: Date
    public var taskID: UUID?
    public var taskTitle: String?
    public var pausedRemaining: TimeInterval?
    public var totalSeconds: TimeInterval

    public init(
        kind: TimerKind,
        startedAt: Date,
        endsAt: Date,
        taskID: UUID? = nil,
        taskTitle: String? = nil,
        pausedRemaining: TimeInterval? = nil,
        totalSeconds: TimeInterval
    ) {
        self.kind = kind
        self.startedAt = startedAt
        self.endsAt = endsAt
        self.taskID = taskID
        self.taskTitle = taskTitle
        self.pausedRemaining = pausedRemaining
        self.totalSeconds = totalSeconds
    }

    public var isPaused: Bool {
        pausedRemaining != nil
    }

    public func remaining(at now: Date) -> TimeInterval {
        if let pausedRemaining {
            return max(0, pausedRemaining)
        }
        return max(0, endsAt.timeIntervalSince(now))
    }

    public func progress(at now: Date) -> Double {
        guard totalSeconds > 0 else { return 0 }
        return min(1, max(0, 1 - remaining(at: now) / totalSeconds))
    }
}

// MARK: - Tasks

public struct TaskItem: Codable, Identifiable, Equatable, Sendable {
    public var id: UUID
    public var title: String
    public var isDone: Bool
    public var createdAt: Date

    public init(id: UUID = UUID(), title: String, isDone: Bool = false, createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.isDone = isDone
        self.createdAt = createdAt
    }
}

// MARK: - Daily statistics

public struct DayRecord: Codable, Equatable, Sendable {
    public var focusSeconds: Double
    public var pomodoros: Int
    public var tasksDone: Int

    public init(focusSeconds: Double = 0, pomodoros: Int = 0, tasksDone: Int = 0) {
        self.focusSeconds = focusSeconds
        self.pomodoros = pomodoros
        self.tasksDone = tasksDone
    }

    public var focusMinutes: Int {
        Int(focusSeconds / 60)
    }
}

// MARK: - Widget snapshot

public struct PetSnapshot: Codable, Equatable, Sendable {
    public struct SnapshotTimer: Codable, Equatable, Sendable {
        public var kind: String
        public var title: String
        public var taskTitle: String?
        public var startedAt: Date
        public var endsAt: Date
        public var isPaused: Bool
        public var pausedRemaining: TimeInterval?
        public var totalSeconds: TimeInterval

        public init(
            kind: String,
            title: String,
            taskTitle: String?,
            startedAt: Date,
            endsAt: Date,
            isPaused: Bool,
            pausedRemaining: TimeInterval?,
            totalSeconds: TimeInterval
        ) {
            self.kind = kind
            self.title = title
            self.taskTitle = taskTitle
            self.startedAt = startedAt
            self.endsAt = endsAt
            self.isPaused = isPaused
            self.pausedRemaining = pausedRemaining
            self.totalSeconds = totalSeconds
        }
    }

    public var petName: String
    public var frame: String
    public var moodEmoji: String
    public var moodTitle: String
    public var activityTitle: String
    public var line: String
    public var focusMinutesToday: Int
    public var pomodorosToday: Int
    public var tasksDoneToday: Int
    public var goalMinutes: Int
    public var streakDays: Int
    public var needs: Needs
    public var timer: SnapshotTimer?
    public var updatedAt: Date

    public init(
        petName: String,
        frame: String,
        moodEmoji: String,
        moodTitle: String,
        activityTitle: String,
        line: String,
        focusMinutesToday: Int,
        pomodorosToday: Int,
        tasksDoneToday: Int,
        goalMinutes: Int,
        streakDays: Int,
        needs: Needs,
        timer: SnapshotTimer?,
        updatedAt: Date
    ) {
        self.petName = petName
        self.frame = frame
        self.moodEmoji = moodEmoji
        self.moodTitle = moodTitle
        self.activityTitle = activityTitle
        self.line = line
        self.focusMinutesToday = focusMinutesToday
        self.pomodorosToday = pomodorosToday
        self.tasksDoneToday = tasksDoneToday
        self.goalMinutes = goalMinutes
        self.streakDays = streakDays
        self.needs = needs
        self.timer = timer
        self.updatedAt = updatedAt
    }

    public var isTimerRunning: Bool {
        timer != nil
    }

    /// Range for `Text(timerInterval:)`. Nil when paused or when there is no timer.
    public var timerRange: ClosedRange<Date>? {
        guard let timer, !timer.isPaused else { return nil }
        let end = max(timer.endsAt, timer.startedAt.addingTimeInterval(1))
        return timer.startedAt...end
    }

    public static var preview: PetSnapshot {
        PetSnapshot(
            petName: "Мотя",
            frame: CatFrame.sit.rawValue,
            moodEmoji: Mood.happy.emoji,
            moodTitle: Mood.happy.title,
            activityTitle: PetActivity.sit.title,
            line: "Я рядом. Погладь меня!",
            focusMinutesToday: 50,
            pomodorosToday: 2,
            tasksDoneToday: 1,
            goalMinutes: 120,
            streakDays: 5,
            needs: Needs(),
            timer: nil,
            updatedAt: Date()
        )
    }
}

// MARK: - Full pet state

public struct PetState: Codable, Equatable, Sendable {
    public static let schemaVersion = 1

    public var schemaVersion: Int
    public var petName: String
    public var needs: Needs
    public var activity: PetActivity
    public var activityStartedAt: Date
    public var activityEndsAt: Date?
    public var isCarried: Bool
    public var positionX: Double
    public var facingRight: Bool
    public var line: String
    public var lineChangedAt: Date
    public var nextLineAt: Date
    public var lastTickAt: Date
    public var lastSeenAt: Date
    public var cooldowns: [String: Date]
    public var timer: FocusTimer?
    public var tasks: [TaskItem]
    public var selectedTaskID: UUID?
    public var days: [String: DayRecord]
    public var goalMinutes: Int
    public var focusMinutes: Int
    public var breakMinutes: Int
    public var quietHoursEnabled: Bool
    public var hapticsEnabled: Bool
    public var rng: PetRNG
    public var totalPets: Int
    public var totalFeeds: Int
    public var totalPlays: Int

    public init(
        schemaVersion: Int,
        petName: String,
        needs: Needs,
        activity: PetActivity,
        activityStartedAt: Date,
        activityEndsAt: Date?,
        isCarried: Bool,
        positionX: Double,
        facingRight: Bool,
        line: String,
        lineChangedAt: Date,
        nextLineAt: Date,
        lastTickAt: Date,
        lastSeenAt: Date,
        cooldowns: [String: Date],
        timer: FocusTimer?,
        tasks: [TaskItem],
        selectedTaskID: UUID?,
        days: [String: DayRecord],
        goalMinutes: Int,
        focusMinutes: Int,
        breakMinutes: Int,
        quietHoursEnabled: Bool,
        hapticsEnabled: Bool,
        rng: PetRNG,
        totalPets: Int,
        totalFeeds: Int,
        totalPlays: Int
    ) {
        self.schemaVersion = schemaVersion
        self.petName = petName
        self.needs = needs
        self.activity = activity
        self.activityStartedAt = activityStartedAt
        self.activityEndsAt = activityEndsAt
        self.isCarried = isCarried
        self.positionX = positionX
        self.facingRight = facingRight
        self.line = line
        self.lineChangedAt = lineChangedAt
        self.nextLineAt = nextLineAt
        self.lastTickAt = lastTickAt
        self.lastSeenAt = lastSeenAt
        self.cooldowns = cooldowns
        self.timer = timer
        self.tasks = tasks
        self.selectedTaskID = selectedTaskID
        self.days = days
        self.goalMinutes = goalMinutes
        self.focusMinutes = focusMinutes
        self.breakMinutes = breakMinutes
        self.quietHoursEnabled = quietHoursEnabled
        self.hapticsEnabled = hapticsEnabled
        self.rng = rng
        self.totalPets = totalPets
        self.totalFeeds = totalFeeds
        self.totalPlays = totalPlays
    }

    public static func fresh(now: Date = Date()) -> PetState {
        var rng = PetRNG()
        let line = rng.pick(PetLines.sit)
        return PetState(
            schemaVersion: schemaVersion,
            petName: "Мотя",
            needs: Needs(),
            activity: .sit,
            activityStartedAt: now,
            activityEndsAt: now.addingTimeInterval(8),
            isCarried: false,
            positionX: 0.5,
            facingRight: true,
            line: line,
            lineChangedAt: now,
            nextLineAt: now.addingTimeInterval(28),
            lastTickAt: now,
            lastSeenAt: now,
            cooldowns: [:],
            timer: nil,
            tasks: [],
            selectedTaskID: nil,
            days: [:],
            goalMinutes: 120,
            focusMinutes: 25,
            breakMinutes: 5,
            quietHoursEnabled: false,
            hapticsEnabled: true,
            rng: rng,
            totalPets: 0,
            totalFeeds: 0,
            totalPlays: 0
        )
    }

    private enum CodingKeys: String, CodingKey {
        case schemaVersion, petName, needs, activity, activityStartedAt, activityEndsAt
        case isCarried, positionX, facingRight, line, lineChangedAt, nextLineAt
        case lastTickAt, lastSeenAt, cooldowns, timer, tasks, selectedTaskID, days
        case goalMinutes, focusMinutes, breakMinutes, quietHoursEnabled, hapticsEnabled
        case rng, totalPets, totalFeeds, totalPlays
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let now = Date()
        var activity = try c.decodeIfPresent(PetActivity.self, forKey: .activity) ?? .sit
        let timer = try c.decodeIfPresent(FocusTimer.self, forKey: .timer)
        if activity == .work && timer == nil {
            activity = .sit
        }
        self.schemaVersion = try c.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? PetState.schemaVersion
        self.petName = try c.decodeIfPresent(String.self, forKey: .petName) ?? "Мотя"
        self.needs = try c.decodeIfPresent(Needs.self, forKey: .needs) ?? Needs()
        self.activity = activity
        self.activityStartedAt = try c.decodeIfPresent(Date.self, forKey: .activityStartedAt) ?? now
        self.activityEndsAt = try c.decodeIfPresent(Date.self, forKey: .activityEndsAt)
        self.isCarried = try c.decodeIfPresent(Bool.self, forKey: .isCarried) ?? false
        self.positionX = try c.decodeIfPresent(Double.self, forKey: .positionX) ?? 0.5
        self.facingRight = try c.decodeIfPresent(Bool.self, forKey: .facingRight) ?? true
        self.line = try c.decodeIfPresent(String.self, forKey: .line) ?? "Мяу!"
        self.lineChangedAt = try c.decodeIfPresent(Date.self, forKey: .lineChangedAt) ?? now
        self.nextLineAt = try c.decodeIfPresent(Date.self, forKey: .nextLineAt) ?? now.addingTimeInterval(28)
        self.lastTickAt = try c.decodeIfPresent(Date.self, forKey: .lastTickAt) ?? now
        self.lastSeenAt = try c.decodeIfPresent(Date.self, forKey: .lastSeenAt) ?? now
        self.cooldowns = try c.decodeIfPresent([String: Date].self, forKey: .cooldowns) ?? [:]
        self.timer = timer
        self.tasks = try c.decodeIfPresent([TaskItem].self, forKey: .tasks) ?? []
        self.selectedTaskID = try c.decodeIfPresent(UUID.self, forKey: .selectedTaskID)
        self.days = try c.decodeIfPresent([String: DayRecord].self, forKey: .days) ?? [:]
        self.goalMinutes = try c.decodeIfPresent(Int.self, forKey: .goalMinutes) ?? 120
        self.focusMinutes = try c.decodeIfPresent(Int.self, forKey: .focusMinutes) ?? 25
        self.breakMinutes = try c.decodeIfPresent(Int.self, forKey: .breakMinutes) ?? 5
        self.quietHoursEnabled = try c.decodeIfPresent(Bool.self, forKey: .quietHoursEnabled) ?? false
        self.hapticsEnabled = try c.decodeIfPresent(Bool.self, forKey: .hapticsEnabled) ?? true
        self.rng = try c.decodeIfPresent(PetRNG.self, forKey: .rng) ?? PetRNG()
        self.totalPets = try c.decodeIfPresent(Int.self, forKey: .totalPets) ?? 0
        self.totalFeeds = try c.decodeIfPresent(Int.self, forKey: .totalFeeds) ?? 0
        self.totalPlays = try c.decodeIfPresent(Int.self, forKey: .totalPlays) ?? 0
    }
}

// MARK: - Formatting

public enum PetFormat {
    public static func clock(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded(.up)))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    public static func hoursMinutes(_ minutes: Int) -> String {
        let value = max(0, minutes)
        let hours = value / 60
        let mins = value % 60
        if hours > 0 && mins > 0 {
            return "\(hours) ч \(mins) мин"
        }
        if hours > 0 {
            return "\(hours) ч"
        }
        return "\(mins) мин"
    }
}
