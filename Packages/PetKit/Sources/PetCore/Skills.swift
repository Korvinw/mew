import Foundation

// MARK: - Skill catalogue

public enum SkillID: String, CaseIterable, Codable, Sendable {
    case wander, rest, sleep, play, eat, lounger, winter

    public var title: String {
        switch self {
        case .wander: return "Прогулка"
        case .rest: return "Отдых"
        case .sleep: return "Сон"
        case .play: return "Игра"
        case .eat: return "Перекус"
        case .lounger: return "Лежанка"
        case .winter: return "Зимние забавы"
        }
    }

    public var icon: String {
        switch self {
        case .wander: return "figure.walk"
        case .rest: return "cup.and.saucer.fill"
        case .sleep: return "moon.zzz.fill"
        case .play: return "tennisball.fill"
        case .eat: return "fork.knife"
        case .lounger: return "sofa.fill"
        case .winter: return "snowflake"
        }
    }
}

public struct SkillDefinition: Equatable, Sendable {
    public let id: SkillID
    public let title: String
    public let summary: String
    public let duration: ClosedRange<Double>?
    public let cooldown: TimeInterval

    public init(id: SkillID, title: String, summary: String, duration: ClosedRange<Double>?, cooldown: TimeInterval) {
        self.id = id
        self.title = title
        self.summary = summary
        self.duration = duration
        self.cooldown = cooldown
    }
}

public enum SkillBook {
    public static let all: [SkillDefinition] = [
        SkillDefinition(id: .wander, title: "Прогулка", summary: "Котик ходит по комнате.", duration: 4...9, cooldown: 0),
        SkillDefinition(id: .rest, title: "Отдых", summary: "Котик сидит и смотрит по сторонам.", duration: 6...14, cooldown: 0),
        SkillDefinition(id: .sleep, title: "Сон", summary: "Котик спит, пока не выспится.", duration: nil, cooldown: 45),
        SkillDefinition(id: .play, title: "Игра", summary: "Котик играет сам с собой.", duration: 3.5...5.5, cooldown: 70),
        SkillDefinition(id: .eat, title: "Перекус", summary: "Котик находит что-то вкусное.", duration: 5...5, cooldown: 600),
        SkillDefinition(id: .lounger, title: "Лежанка", summary: "Котик лежит на мягкой лежанке.", duration: 8...15, cooldown: 45),
        SkillDefinition(id: .winter, title: "Зимние забавы", summary: "Котик ловит снежинки, наряжает ёлку, готовит подарки и греет лапки.", duration: 4.5...8, cooldown: 26)
    ]

    public static func definition(_ id: SkillID) -> SkillDefinition {
        all.first(where: { $0.id == id }) ?? all[0]
    }
}

public struct SkillChoice: Equatable, Sendable {
    public let skill: SkillID
    public let activity: PetActivity
    public let duration: TimeInterval?
    public let line: String
    public let cooldown: TimeInterval
    public let food: Double

    public init(skill: SkillID, activity: PetActivity, duration: TimeInterval?, line: String, cooldown: TimeInterval, food: Double) {
        self.skill = skill
        self.activity = activity
        self.duration = duration
        self.line = line
        self.cooldown = cooldown
        self.food = food
    }
}

// MARK: - Planner (utility AI + rules)

/// Picks what the cat wants to do next. Each skill gets a score from the
/// current needs, the time of day and active rules. The best score wins.
public enum SkillPlanner {

    /// Quiet hours rule: no play, more sleep between 23:00 and 07:00.
    public static func isQuietHours(state: PetState, now: Date, calendar: Calendar = .current) -> Bool {
        guard state.quietHoursEnabled else { return false }
        let hour = calendar.component(.hour, from: now)
        return hour >= 23 || hour < 7
    }

    /// Winter months (December to February) or a winter scene.
    public static func isWinterSeason(state: PetState, now: Date, calendar: Calendar = .current) -> Bool {
        if state.scene.isWinter { return true }
        let month = calendar.component(.month, from: now)
        return month == 12 || month == 1 || month == 2
    }

    public static func choose(state: PetState, now: Date, calendar: Calendar = .current, rng: inout PetRNG) -> SkillChoice {
        let quiet = isQuietHours(state: state, now: now, calendar: calendar)
        let hour = calendar.component(.hour, from: now)
        let timerRunning = state.timer != nil

        var offers: [(SkillID, Double)] = []

        // Sleep: strong need below 25 energy, gentle pull below 60, extra at night.
        var sleepScore = 0.0
        if state.needs.energy < 25 {
            sleepScore = 130
        } else if state.needs.energy < 60 {
            sleepScore = 62 - state.needs.energy
        }
        if hour >= 23 || hour < 7 { sleepScore += 22 }
        if quiet { sleepScore += 12 }
        // Rule: do not fall asleep during a focus session.
        if timerRunning { sleepScore = -1 }
        if (state.cooldowns["sleep"] ?? .distantPast) > now { sleepScore = -1 }
        if state.needs.energy < 12 && !timerRunning { sleepScore = 200 }
        offers.append((.sleep, sleepScore))

        // Snack: only when hungry, with a long cooldown.
        var eatScore = -1.0
        if state.needs.satiety < 40 { eatScore = (42 - state.needs.satiety) * 2.2 }
        if (state.cooldowns["eat"] ?? .distantPast) > now { eatScore = -1 }
        offers.append((.eat, eatScore))

        // Play: bored or lonely and has energy. Disabled in quiet hours.
        var playScore = -1.0
        if state.needs.energy > 35 && !quiet {
            playScore = max(0, state.needs.boredom - 35) * 1.1 + max(0, 55 - state.needs.affection) * 0.7
        }
        if (state.cooldowns["play"] ?? .distantPast) > now { playScore = -1 }
        offers.append((.play, playScore))

        // Wander: the default filler when awake.
        var walkScore = -1.0
        if state.needs.energy > 22 { walkScore = 20 + state.needs.boredom * 0.42 }
        offers.append((.wander, walkScore))

        // Rest: always available fallback.
        let restScore = 18 + max(0, 100 - state.needs.energy) * 0.18 + (quiet ? 10 : 0)
        offers.append((.rest, restScore))

        // Lounger: a soft break when the cat is a little tired and not bored.
        var loungerScore = -1.0
        if state.needs.energy > 22 && !quiet && !timerRunning {
            loungerScore = 33 - abs(state.needs.energy - 45) * 0.22 + max(0, 55 - state.needs.boredom) * 0.22
        }
        if (state.cooldowns["lounger"] ?? .distantPast) > now { loungerScore = -1 }
        offers.append((.lounger, loungerScore))

        // Winter games: in winter months or in any winter scene.
        var winterScore = -1.0
        if isWinterSeason(state: state, now: now, calendar: calendar) && state.needs.energy > 28 && !quiet && !timerRunning {
            winterScore = 25 + state.needs.boredom * 0.36 + (state.scene.isWinter ? 14 : 0)
        }
        if (state.cooldowns["winter"] ?? .distantPast) > now { winterScore = -1 }
        offers.append((.winter, winterScore))

        var bestSkill: SkillID = .rest
        var bestScore = -Double.infinity
        for (skill, base) in offers {
            let score = base <= 0 ? -1000 + rng.unit() : base + rng.unit() * 3
            if score > bestScore {
                bestScore = score
                bestSkill = skill
            }
        }

        switch bestSkill {
        case .sleep:
            let def = SkillBook.definition(.sleep)
            return SkillChoice(
                skill: .sleep,
                activity: .sleep,
                duration: nil,
                line: rng.pick(PetLines.sleep),
                cooldown: def.cooldown,
                food: 0
            )
        case .eat:
            let def = SkillBook.definition(.eat)
            return SkillChoice(
                skill: .eat,
                activity: .eat,
                duration: rng.time(def.duration ?? 5.0...5.0),
                line: rng.pick(PetLines.eat),
                cooldown: def.cooldown,
                food: 28
            )
        case .play:
            let def = SkillBook.definition(.play)
            return SkillChoice(
                skill: .play,
                activity: .play,
                duration: rng.time(def.duration ?? 4.0...4.0),
                line: rng.pick(PetLines.play),
                cooldown: def.cooldown,
                food: 0
            )
        case .wander:
            let def = SkillBook.definition(.wander)
            return SkillChoice(
                skill: .wander,
                activity: .walk,
                duration: rng.time(def.duration ?? 5.0...5.0),
                line: rng.pick(PetLines.walk),
                cooldown: 0,
                food: 0
            )
        case .lounger:
            let def = SkillBook.definition(.lounger)
            return SkillChoice(
                skill: .lounger,
                activity: .lounger,
                duration: rng.time(def.duration ?? 9.0...9.0),
                line: rng.pick(PetLines.lounger),
                cooldown: def.cooldown,
                food: 0
            )
        case .winter:
            let def = SkillBook.definition(.winter)
            let options: [(PetActivity, [String])] = [
                (.catchSnow, PetLines.catchSnow),
                (.garland, PetLines.garland),
                (.gift, PetLines.gift),
                (.decorateTree, PetLines.decorateTree),
                (.snowball, PetLines.snowball),
                (.shakeSnow, PetLines.shakeSnow),
                (.warmPaws, PetLines.warmPaws)
            ]
            let pick = rng.pick(options)
            return SkillChoice(
                skill: .winter,
                activity: pick.0,
                duration: rng.time(def.duration ?? 6.0...6.0),
                line: rng.pick(pick.1),
                cooldown: def.cooldown,
                food: 0
            )
        case .rest:
            let def = SkillBook.definition(.rest)
            let line: String
            if quiet && rng.unit() < 0.5 {
                line = rng.pick(PetLines.night)
            } else {
                line = rng.pick(PetLines.sit)
            }
            return SkillChoice(
                skill: .rest,
                activity: .sit,
                duration: rng.time(def.duration ?? 8.0...8.0),
                line: line,
                cooldown: 0,
                food: 0
            )
        }
    }
}
