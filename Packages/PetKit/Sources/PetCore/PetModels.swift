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
    case lounger, tree, gift, snowflake, garland, snowball, shake, warmpaws
    case lie1, lie2, stretch1, stretch2, skate1, skate2
}

public enum PetActivity: String, Codable, Sendable {
    case sit, walk, sleep, work, play, eat
    case lounger, decorateTree, gift, catchSnow, garland, snowball, shakeSnow, warmPaws
    case lie, stretch, skate

    public var title: String {
        switch self {
        case .sit: return "сидит"
        case .walk: return "гуляет"
        case .sleep: return "спит"
        case .work: return "работает с тобой"
        case .play: return "играет"
        case .eat: return "кушает"
        case .lounger: return "лежит на лежанке"
        case .decorateTree: return "наряжает ёлку"
        case .gift: return "готовит подарки"
        case .catchSnow: return "ловит снежинки"
        case .garland: return "вешает гирлянду"
        case .snowball: return "кидается снежками"
        case .shakeSnow: return "стряхивает снег"
        case .warmPaws: return "греет лапки"
        case .lie: return "лежит"
        case .stretch: return "потягивается"
        case .skate: return "едет на скейте"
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
        case .lounger: return .lounger
        case .decorateTree: return .tree
        case .gift: return .gift
        case .catchSnow: return .snowflake
        case .garland: return .garland
        case .snowball: return .snowball
        case .shakeSnow: return .shake
        case .warmPaws: return .warmpaws
        case .lie: return .lie1
        case .stretch: return .stretch1
        case .skate: return .skate1
        }
    }

    public var isWinter: Bool {
        switch self {
        case .decorateTree, .gift, .catchSnow, .garland, .snowball, .shakeSnow, .warmPaws:
            return true
        default:
            return false
        }
    }
}

// MARK: - Look and scene

public enum CatGender: String, Codable, CaseIterable, Sendable {
    case boy, girl

    public var title: String { self == .boy ? "Котик" : "Кошечка" }
    public var noun: String { self == .boy ? "котик" : "кошечка" }
}

public enum CatCoat: String, Codable, CaseIterable, Sendable {
    case cream, ginger, gray, charcoal, cocoa, snow

    public var title: String {
        switch self {
        case .cream: return "Кремовый"
        case .ginger: return "Рыжий"
        case .gray: return "Серый"
        case .charcoal: return "Чёрный"
        case .cocoa: return "Шоколадный"
        case .snow: return "Белый"
        }
    }

    public var furHex: String {
        switch self {
        case .cream: return "F6E4CB"
        case .ginger: return "F3A65E"
        case .gray: return "B7BDC8"
        case .charcoal: return "3E3F47"
        case .cocoa: return "8A5C44"
        case .snow: return "F4F5F8"
        }
    }

    public var stripeHex: String {
        switch self {
        case .cream: return "E9B585"
        case .ginger: return "C96A2B"
        case .gray: return "7E8693"
        case .charcoal: return "26272E"
        case .cocoa: return "54331F"
        case .snow: return "DCE2EB"
        }
    }
}

public enum CatOutfit: String, Codable, CaseIterable, Sendable {
    case none, sweater, scarf

    public var title: String {
        switch self {
        case .none: return "Без одежды"
        case .sweater: return "Свитер"
        case .scarf: return "Шарф"
        }
    }
}

public enum CatHeadwear: String, Codable, CaseIterable, Sendable {
    case none, santa, beanie

    public var title: String {
        switch self {
        case .none: return "Без шапки"
        case .santa: return "Шапка Санты"
        case .beanie: return "Шапка с помпоном"
        }
    }
}

public enum CatEyewear: String, Codable, CaseIterable, Sendable {
    case none, round, sun

    public var title: String {
        switch self {
        case .none: return "Без очков"
        case .round: return "Круглые очки"
        case .sun: return "Солнечные очки"
        }
    }
}

public struct CatLook: Codable, Equatable, Hashable, Sendable {
    public var coat: CatCoat
    public var outfit: CatOutfit
    public var headwear: CatHeadwear
    public var eyewear: CatEyewear
    public var gender: CatGender

    public init(
        coat: CatCoat = .cream,
        outfit: CatOutfit = .none,
        headwear: CatHeadwear = .none,
        eyewear: CatEyewear = .none,
        gender: CatGender = .boy
    ) {
        self.coat = coat
        self.outfit = outfit
        self.headwear = headwear
        self.eyewear = eyewear
        self.gender = gender
    }

    public static let standard = CatLook()
}

public enum PetScene: String, Codable, CaseIterable, Sendable {
    case cozy, winter, newyear, city, meadow, beach, autumn, rain, tent, snow

    public var title: String {
        switch self {
        case .cozy: return "Уютная комната"
        case .winter: return "Зимнее окно"
        case .newyear: return "Новый год"
        case .city: return "Ночной город"
        case .meadow: return "Летний луг"
        case .beach: return "Закат на море"
        case .autumn: return "Осенний парк"
        case .rain: return "Дождливое окно"
        case .tent: return "Ночной лагерь"
        case .snow: return "Снежная поляна"
        }
    }

    /// Scenes where winter games are always in season.
    public var isWinter: Bool {
        self == .winter || self == .newyear || self == .snow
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
    public var look: CatLook
    public var scene: PetScene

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
        updatedAt: Date,
        look: CatLook = .standard,
        scene: PetScene = .cozy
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
        self.look = look
        self.scene = scene
    }

    private enum CodingKeys: String, CodingKey {
        case petName, frame, moodEmoji, moodTitle, activityTitle, line
        case focusMinutesToday, pomodorosToday, tasksDoneToday, goalMinutes, streakDays
        case needs, timer, updatedAt, look, scene
    }

    /// Tolerant decoder: snapshots saved by older versions have no look or scene.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.petName = try c.decodeIfPresent(String.self, forKey: .petName) ?? "Мотя"
        self.frame = try c.decodeIfPresent(String.self, forKey: .frame) ?? CatFrame.sit.rawValue
        self.moodEmoji = try c.decodeIfPresent(String.self, forKey: .moodEmoji) ?? Mood.happy.emoji
        self.moodTitle = try c.decodeIfPresent(String.self, forKey: .moodTitle) ?? Mood.happy.title
        self.activityTitle = try c.decodeIfPresent(String.self, forKey: .activityTitle) ?? PetActivity.sit.title
        self.line = try c.decodeIfPresent(String.self, forKey: .line) ?? "Мяу!"
        self.focusMinutesToday = try c.decodeIfPresent(Int.self, forKey: .focusMinutesToday) ?? 0
        self.pomodorosToday = try c.decodeIfPresent(Int.self, forKey: .pomodorosToday) ?? 0
        self.tasksDoneToday = try c.decodeIfPresent(Int.self, forKey: .tasksDoneToday) ?? 0
        self.goalMinutes = try c.decodeIfPresent(Int.self, forKey: .goalMinutes) ?? 120
        self.streakDays = try c.decodeIfPresent(Int.self, forKey: .streakDays) ?? 0
        self.needs = try c.decodeIfPresent(Needs.self, forKey: .needs) ?? Needs()
        self.timer = try c.decodeIfPresent(SnapshotTimer.self, forKey: .timer)
        self.updatedAt = try c.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
        self.look = try c.decodeIfPresent(CatLook.self, forKey: .look) ?? .standard
        self.scene = try c.decodeIfPresent(PetScene.self, forKey: .scene) ?? .cozy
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
    public var look: CatLook
    public var scene: PetScene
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
    public var soundEnabled: Bool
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
        totalPlays: Int,
        look: CatLook = .standard,
        scene: PetScene = .cozy,
        soundEnabled: Bool = true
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
        self.soundEnabled = soundEnabled
        self.rng = rng
        self.totalPets = totalPets
        self.totalFeeds = totalFeeds
        self.totalPlays = totalPlays
        self.look = look
        self.scene = scene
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
        case goalMinutes, focusMinutes, breakMinutes, quietHoursEnabled, hapticsEnabled, soundEnabled
        case rng, totalPets, totalFeeds, totalPlays, look, scene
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
        self.soundEnabled = try c.decodeIfPresent(Bool.self, forKey: .soundEnabled) ?? true
        self.rng = try c.decodeIfPresent(PetRNG.self, forKey: .rng) ?? PetRNG()
        self.totalPets = try c.decodeIfPresent(Int.self, forKey: .totalPets) ?? 0
        self.totalFeeds = try c.decodeIfPresent(Int.self, forKey: .totalFeeds) ?? 0
        self.totalPlays = try c.decodeIfPresent(Int.self, forKey: .totalPlays) ?? 0
        self.look = try c.decodeIfPresent(CatLook.self, forKey: .look) ?? .standard
        self.scene = try c.decodeIfPresent(PetScene.self, forKey: .scene) ?? .cozy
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
