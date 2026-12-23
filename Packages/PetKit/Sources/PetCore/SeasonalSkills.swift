import Foundation

// MARK: - Seasonal skill sets (data from `Resources/seasonal_skills.json`)

/// One seasonal skill set: when it is in season, which activities it offers
/// and how the planner scores it.
public struct SeasonalSet: Codable, Equatable, Sendable {
    public struct Activity: Codable, Equatable, Sendable {
        public var activity: PetActivity
        public var lines: [String]
    }

    public var id: String
    public var title: String
    public var icon: String
    public var summary: String
    public var months: [Int]
    public var scenes: [PetScene]
    public var duration: [Double]
    public var cooldown: TimeInterval
    public var weight: Double
    public var boredom: Double
    public var sceneBonus: Double
    public var minEnergy: Double
    public var activities: [Activity]

    /// Skill that owns this set. Unknown ids are ignored.
    public var skill: SkillID? { SkillID(rawValue: id) }

    public var durationRange: ClosedRange<Double> {
        guard duration.count == 2, duration[1] >= duration[0] else { return 5...7 }
        return duration[0]...duration[1]
    }
}

public enum SeasonalSkills {
    private struct Catalog: Codable {
        var sets: [SeasonalSet]
    }

    /// All sets from the data file, in file order.
    public static let all: [SeasonalSet] = load()

    private static func load() -> [SeasonalSet] {
        let url = Bundle.module.url(forResource: "seasonal_skills", withExtension: "json")
            ?? Bundle.module.url(forResource: "seasonal_skills", withExtension: "json", subdirectory: "Resources")
        guard let url, let data = try? Data(contentsOf: url),
              let catalog = try? JSONDecoder().decode(Catalog.self, from: data) else {
            return []
        }
        return catalog.sets.filter { $0.skill != nil && !$0.activities.isEmpty }
    }

    public static func set(_ skill: SkillID) -> SeasonalSet? {
        all.first { $0.id == skill.rawValue }
    }

    /// A set is active in its months or in its scenes.
    public static func isActive(_ set: SeasonalSet, state: PetState, now: Date, calendar: Calendar = .current) -> Bool {
        if set.scenes.contains(state.scene) { return true }
        let month = calendar.component(.month, from: now)
        return set.months.contains(month)
    }

    public static func active(state: PetState, now: Date, calendar: Calendar = .current) -> [SeasonalSet] {
        all.filter { isActive($0, state: state, now: now, calendar: calendar) }
    }

    /// Lines for an activity from the data file, or nil when the data has none.
    public static func lines(for activity: PetActivity) -> [String]? {
        for set in all {
            if let item = set.activities.first(where: { $0.activity == activity }), !item.lines.isEmpty {
                return item.lines
            }
        }
        return nil
    }
}
