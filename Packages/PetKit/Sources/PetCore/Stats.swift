import Foundation

/// Daily aggregation: focus minutes, pomodoros, tasks and streaks.
public enum Stats {
    /// A day counts for the streak when it has at least this many focus minutes.
    public static let streakThresholdMinutes = 90

    public static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    public static func record(for date: Date, in state: PetState, calendar: Calendar = .current) -> DayRecord {
        state.days[dayKey(for: date, calendar: calendar)] ?? DayRecord()
    }

    public static func todayFocusMinutes(state: PetState, now: Date, calendar: Calendar = .current) -> Int {
        record(for: now, in: state, calendar: calendar).focusMinutes
    }

    public static func todayPomodoros(state: PetState, now: Date, calendar: Calendar = .current) -> Int {
        record(for: now, in: state, calendar: calendar).pomodoros
    }

    public static func todayTasksDone(state: PetState, now: Date, calendar: Calendar = .current) -> Int {
        record(for: now, in: state, calendar: calendar).tasksDone
    }

    public static func progressToday(state: PetState, now: Date, calendar: Calendar = .current) -> Double {
        let goal = max(1, state.goalMinutes)
        return min(1, max(0, Double(todayFocusMinutes(state: state, now: now, calendar: calendar)) / Double(goal)))
    }

    /// Consecutive days with at least `streakThresholdMinutes` of focus.
    /// Today counts only if the goal for the streak is already reached.
    public static func streak(state: PetState, now: Date, calendar: Calendar = .current) -> Int {
        var day = calendar.startOfDay(for: now)
        if record(for: day, in: state, calendar: calendar).focusMinutes < streakThresholdMinutes {
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = previous
        }
        var count = 0
        while record(for: day, in: state, calendar: calendar).focusMinutes >= streakThresholdMinutes {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    public struct WeekBar: Identifiable, Equatable, Sendable {
        public let id: String
        public let date: Date
        public let weekday: String
        public let minutes: Int
        public let isToday: Bool
    }

    /// Seven bars, oldest first, today last.
    public static func week(state: PetState, now: Date, calendar: Calendar = .current) -> [WeekBar] {
        let names = ["Вс", "Пн", "Вт", "Ср", "Чт", "Пт", "Сб"]
        let today = calendar.startOfDay(for: now)
        var bars: [WeekBar] = []
        for offset in stride(from: 6, through: 0, by: -1) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let weekdayIndex = max(0, min(6, calendar.component(.weekday, from: day) - 1))
            let key = dayKey(for: day, calendar: calendar)
            bars.append(
                WeekBar(
                    id: key,
                    date: day,
                    weekday: names[weekdayIndex],
                    minutes: record(for: day, in: state, calendar: calendar).focusMinutes,
                    isToday: offset == 0
                )
            )
        }
        return bars
    }
}
