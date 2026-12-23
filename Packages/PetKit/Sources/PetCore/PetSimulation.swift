import Foundation

// MARK: - Events

public enum PetEvent: Equatable, Sendable {
    case activityChanged(PetActivity)
    case timerCompleted(TimerKind)
    case lineChanged
}

// MARK: - Simulation

/// Pure, deterministic simulation. Every function takes `state` by `inout` and
/// the current time. The same save and the same time steps give the same result.
public enum PetSimulation {

    // MARK: Tick

    /// One step of at most 60 seconds. Use `catchUp` to advance over a long gap.
    @discardableResult
    public static func tick(_ state: inout PetState, now: Date, calendar: Calendar = .current) -> [PetEvent] {
        let rawDelta = now.timeIntervalSince(state.lastTickAt)
        guard rawDelta > 0 else { return [] }
        let delta = min(rawDelta, 60)
        let stepNow = state.lastTickAt.addingTimeInterval(delta)
        state.lastTickAt = stepNow
        var events: [PetEvent] = []

        applyDrift(&state, delta: delta)

        // 1. Finish the timer when time is up (even while the cat is held).
        if let timer = state.timer, !timer.isPaused, stepNow >= timer.endsAt {
            events += completeTimer(&state, at: stepNow, calendar: calendar)
        }

        // Carried cat: needs still decay, but it does nothing on its own.
        if state.isCarried { return events }

        // 2. Rule: "work" only exists while a focus timer is running.
        if state.activity == .work && state.timer == nil {
            decideNext(&state, now: stepNow, calendar: calendar, events: &events)
        }

        // 3. Walk around the room.
        if state.activity == .walk {
            move(&state, delta: delta)
        }

        // 4. Natural sleep ends when energy is full. A manual nap has an end
        // time and ends on time. Other timed skills end on time too.
        if state.activity == .sleep {
            let timedNap = state.activityEndsAt
            let napOver = timedNap.map { stepNow >= $0 } ?? false
            let restedFull = timedNap == nil && state.needs.energy >= 86 && state.timer == nil
            if restedFull || napOver {
                state.cooldowns["sleep"] = stepNow.addingTimeInterval(30)
                let line = state.rng.pick(PetLines.wokeUp)
                decideNext(&state, now: stepNow, calendar: calendar, events: &events, preferredLine: line)
            }
        } else if state.activity != .work, let endsAt = state.activityEndsAt, stepNow >= endsAt {
            decideNext(&state, now: stepNow, calendar: calendar, events: &events)
        }

        // 5. Refresh the speech line now and then while idle.
        if stepNow >= state.nextLineAt && (state.activity == .sit || state.activity == .walk) {
            let activity = state.activity
            let line: String
            if activity == .walk {
                line = state.rng.pick(PetLines.walk)
            } else {
                line = state.rng.pick(PetLines.sit)
            }
            say(&state, line, now: stepNow, events: &events)
            let nextLine = stepNow.addingTimeInterval(state.rng.time(26...44))
            state.nextLineAt = nextLine
        }

        return events
    }

    /// Advances the state from `lastTickAt` to `now` in 60-second steps.
    /// Gaps longer than 7 days are treated as 7 days.
    @discardableResult
    public static func catchUp(_ state: inout PetState, to now: Date, calendar: Calendar = .current) -> [PetEvent] {
        var events: [PetEvent] = []
        if now <= state.lastTickAt {
            state.lastTickAt = now
            return events
        }
        let earliest = now.addingTimeInterval(-7 * 24 * 3600)
        if state.lastTickAt < earliest {
            state.lastTickAt = earliest
        }
        while state.lastTickAt < now {
            let next = min(now, state.lastTickAt.addingTimeInterval(60))
            events += tick(&state, now: next, calendar: calendar)
        }
        return events
    }

    // MARK: Needs

    private static func applyDrift(_ state: inout PetState, delta: TimeInterval) {
        let hours = delta / 3600
        switch state.activity {
        case .sleep:
            state.needs.energy += 22 * hours
            state.needs.satiety -= 2.5 * hours
            state.needs.boredom -= 5 * hours
            state.needs.affection -= 1.2 * hours
        case .work:
            state.needs.energy -= 7 * hours
            state.needs.satiety -= 6 * hours
            state.needs.boredom -= 4 * hours
            state.needs.affection += 2 * hours
        case .play:
            state.needs.energy -= 12 * hours
            state.needs.satiety -= 7 * hours
            state.needs.boredom -= 16 * hours
            state.needs.affection += 6 * hours
        case .eat:
            state.needs.satiety += 4 * hours
            state.needs.energy -= 6 * hours
            state.needs.boredom += 2 * hours
            state.needs.affection -= 3 * hours
        case .lounger:
            state.needs.energy += 5 * hours
            state.needs.satiety -= 5 * hours
            state.needs.boredom -= 5 * hours
            state.needs.affection -= 2 * hours
        case .decorateTree, .gift, .catchSnow, .garland, .snowball, .shakeSnow, .warmPaws:
            state.needs.energy -= 11 * hours
            state.needs.satiety -= 7 * hours
            state.needs.boredom -= 15 * hours
            state.needs.affection += 5 * hours
        case .lie:
            state.needs.energy += 6 * hours
            state.needs.satiety -= 5 * hours
            state.needs.boredom -= 5 * hours
            state.needs.affection -= 2 * hours
        case .stretch:
            state.needs.energy += 2 * hours
            state.needs.satiety -= 5 * hours
            state.needs.boredom -= 6 * hours
            state.needs.affection += 1 * hours
        case .skate:
            state.needs.energy -= 12 * hours
            state.needs.satiety -= 7 * hours
            state.needs.boredom -= 16 * hours
            state.needs.affection += 6 * hours
        case .sit, .walk:
            state.needs.energy -= 8 * hours
            state.needs.satiety -= 6 * hours
            state.needs.boredom += 11 * hours
            state.needs.affection -= 4 * hours
        }
        state.needs.clamp()
    }

    // MARK: Movement

    private static func move(_ state: inout PetState, delta: TimeInterval) {
        let speed = 0.085
        let minX = 0.08
        let maxX = 0.92
        let direction = state.facingRight ? 1.0 : -1.0
        var x = state.positionX + direction * speed * delta
        if x <= minX {
            x = minX
            state.facingRight = true
        } else if x >= maxX {
            x = maxX
            state.facingRight = false
        }
        state.positionX = min(maxX, max(minX, x))
    }

    // MARK: Decision making

    /// Picks the next activity: a running timer wins, otherwise the skill
    /// planner chooses. Applies the choice to the state.
    public static func decideNext(
        _ state: inout PetState,
        now: Date,
        calendar: Calendar = .current,
        events: inout [PetEvent],
        preferredLine: String? = nil
    ) {
        if state.isCarried { return }

        // Rule: during focus the cat works with the user.
        if let timer = state.timer {
            let line: String
            if let preferredLine {
                line = preferredLine
            } else if timer.kind == .focus {
                line = state.rng.pick(PetLines.work)
            } else {
                line = state.rng.pick(PetLines.restTogether)
            }
            let activity: PetActivity = timer.kind == .focus ? .work : .sit
            setActivity(&state, activity, now: now, duration: nil, line: line, events: &events)
            return
        }

        var rng = state.rng
        let choice = SkillPlanner.choose(state: state, now: now, calendar: calendar, rng: &rng)
        state.rng = rng
        if choice.food > 0 {
            state.needs.satiety += choice.food
            state.needs.clamp()
        }
        if choice.cooldown > 0 {
            state.cooldowns[choice.skill.rawValue] = now.addingTimeInterval(choice.cooldown)
        }
        let line = preferredLine ?? choice.line
        setActivity(
            &state,
            choice.activity,
            now: now,
            duration: choice.duration,
            line: line,
            events: &events
        )
    }

    public static func setActivity(
        _ state: inout PetState,
        _ activity: PetActivity,
        now: Date,
        duration: TimeInterval?,
        line: String,
        events: inout [PetEvent]
    ) {
        if state.activity != activity {
            state.activity = activity
            state.activityStartedAt = now
            events.append(.activityChanged(activity))
        }
        state.activityEndsAt = duration.map { now.addingTimeInterval($0) }
        say(&state, line, now: now, events: &events)
    }

    private static func say(_ state: inout PetState, _ line: String, now: Date, events: inout [PetEvent]) {
        if state.line != line {
            state.line = line
            events.append(.lineChanged)
        }
        state.lineChangedAt = now
        state.nextLineAt = now.addingTimeInterval(30)
    }

    // MARK: Timer

    @discardableResult
    public static func startFocus(
        _ state: inout PetState,
        minutes: Int,
        taskID: UUID?,
        taskTitle: String?,
        now: Date
    ) -> [PetEvent] {
        guard state.timer == nil else { return [] }
        let total = Double(max(1, minutes)) * 60
        let title = taskTitle ?? state.tasks.first(where: { $0.id == taskID })?.title
        state.timer = FocusTimer(
            kind: .focus,
            startedAt: now,
            endsAt: now.addingTimeInterval(total),
            taskID: taskID,
            taskTitle: title,
            pausedRemaining: nil,
            totalSeconds: total
        )
        state.isCarried = false
        var events: [PetEvent] = []
        let line = state.rng.pick(PetLines.focusStarted)
        setActivity(&state, .work, now: now, duration: nil, line: line, events: &events)
        return events
    }

    @discardableResult
    public static func startBreak(_ state: inout PetState, minutes: Int, now: Date) -> [PetEvent] {
        guard state.timer == nil else { return [] }
        let total = Double(max(1, minutes)) * 60
        state.timer = FocusTimer(
            kind: .shortBreak,
            startedAt: now,
            endsAt: now.addingTimeInterval(total),
            taskID: nil,
            taskTitle: nil,
            pausedRemaining: nil,
            totalSeconds: total
        )
        state.isCarried = false
        var events: [PetEvent] = []
        let line = state.rng.pick(PetLines.breakStarted)
        setActivity(&state, .sit, now: now, duration: nil, line: line, events: &events)
        return events
    }

    @discardableResult
    public static func togglePause(_ state: inout PetState, now: Date) -> [PetEvent] {
        guard var timer = state.timer else { return [] }
        if let remaining = timer.pausedRemaining {
            timer.pausedRemaining = nil
            timer.endsAt = now.addingTimeInterval(max(1, remaining))
        } else {
            timer.pausedRemaining = max(0, timer.endsAt.timeIntervalSince(now))
        }
        state.timer = timer
        return []
    }

    /// Finishes the timer early. Elapsed focus time is counted, but the
    /// pomodoro is not, because it was not completed.
    @discardableResult
    public static func stopTimer(_ state: inout PetState, now: Date, calendar: Calendar = .current) -> [PetEvent] {
        guard let timer = state.timer else { return [] }
        state.timer = nil
        var events: [PetEvent] = []
        if timer.kind == .focus {
            let elapsed = max(0, timer.totalSeconds - timer.remaining(at: now))
            if elapsed >= 1 {
                let key = Stats.dayKey(for: now, calendar: calendar)
                var record = state.days[key] ?? DayRecord()
                record.focusSeconds += elapsed
                state.days[key] = record
            }
        }
        let line = state.rng.pick(PetLines.stopped)
        setActivity(&state, .sit, now: now, duration: 6, line: line, events: &events)
        return events
    }

    @discardableResult
    public static func completeTimer(_ state: inout PetState, at now: Date, calendar: Calendar = .current) -> [PetEvent] {
        guard let timer = state.timer else { return [] }
        state.timer = nil
        var events: [PetEvent] = []
        let key = Stats.dayKey(for: now, calendar: calendar)
        switch timer.kind {
        case .focus:
            var record = state.days[key] ?? DayRecord()
            record.focusSeconds += timer.totalSeconds
            record.pomodoros += 1
            state.days[key] = record
            let line = state.rng.pick(PetLines.focusDone)
            setActivity(&state, .play, now: now, duration: 5, line: line, events: &events)
        case .shortBreak:
            let line = state.rng.pick(PetLines.breakDone)
            setActivity(&state, .sit, now: now, duration: 8, line: line, events: &events)
        }
        events.append(.timerCompleted(timer.kind))
        return events
    }

    // MARK: User interactions

    @discardableResult
    public static func petCat(_ state: inout PetState, now: Date) -> [PetEvent] {
        state.totalPets += 1
        state.needs.affection += 8
        state.needs.boredom -= 4
        state.needs.clamp()
        var events: [PetEvent] = []
        if state.isCarried { return events }
        switch state.activity {
        case .sleep:
            let line = state.rng.pick(PetLines.pettingSleep)
            say(&state, line, now: now, events: &events)
        case .work:
            let line = state.rng.pick(PetLines.pettingWork)
            say(&state, line, now: now, events: &events)
        default:
            let line = state.rng.pick(PetLines.petting)
            setActivity(&state, .play, now: now, duration: 2.4, line: line, events: &events)
        }
        return events
    }

    @discardableResult
    public static func feed(_ state: inout PetState, now: Date) -> [PetEvent] {
        state.totalFeeds += 1
        state.isCarried = false
        state.needs.satiety += 40
        state.needs.affection += 3
        state.needs.clamp()
        var events: [PetEvent] = []
        let line = state.rng.pick(PetLines.feeding)
        setActivity(&state, .eat, now: now, duration: 5, line: line, events: &events)
        return events
    }

    @discardableResult
    public static func playWithCat(_ state: inout PetState, now: Date) -> [PetEvent] {
        var events: [PetEvent] = []
        if state.isCarried { return events }
        if state.activity == .sleep || state.needs.energy < 15 {
            let line = state.rng.pick(PetLines.playingTired)
            say(&state, line, now: now, events: &events)
            return events
        }
        state.totalPlays += 1
        state.needs.affection += 10
        state.needs.boredom -= 25
        state.needs.energy -= 6
        state.needs.clamp()
        let line = state.rng.pick(PetLines.playing)
        setActivity(&state, .play, now: now, duration: 4, line: line, events: &events)
        return events
    }

    @discardableResult
    public static func beginDrag(_ state: inout PetState, now: Date) -> [PetEvent] {
        var events: [PetEvent] = []
        if state.isCarried { return events }
        state.isCarried = true
        state.activityEndsAt = nil
        let line = state.rng.pick(PetLines.carried)
        say(&state, line, now: now, events: &events)
        return events
    }

    public static func dragCat(_ state: inout PetState, toX x: Double) {
        state.positionX = min(0.92, max(0.08, x))
    }

    @discardableResult
    public static func endDrag(_ state: inout PetState, now: Date) -> [PetEvent] {
        guard state.isCarried else { return [] }
        state.isCarried = false
        var events: [PetEvent] = []
        let line = state.rng.pick(PetLines.putDown)
        if let timer = state.timer {
            let activity: PetActivity = timer.kind == .focus ? .work : .sit
            setActivity(&state, activity, now: now, duration: nil, line: line, events: &events)
        } else {
            setActivity(&state, .sit, now: now, duration: 2.2, line: line, events: &events)
        }
        return events
    }

    /// Greets the user after a long absence. Also updates `lastSeenAt`.
    @discardableResult
    public static func greetOnReturn(_ state: inout PetState, now: Date) -> [PetEvent] {
        let away = now.timeIntervalSince(state.lastSeenAt)
        state.lastSeenAt = now
        var events: [PetEvent] = []
        guard away > 90 * 60, state.timer == nil, !state.isCarried else { return events }
        if state.activity == .sleep { return events }
        state.needs.affection += 6
        state.needs.clamp()
        let line = state.rng.pick(PetLines.greeting)
        setActivity(&state, .play, now: now, duration: 3.5, line: line, events: &events)
        return events
    }

    // MARK: Tasks

    @discardableResult
    public static func addTask(_ state: inout PetState, title: String, now: Date) -> TaskItem? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let task = TaskItem(title: trimmed, createdAt: now)
        state.tasks.insert(task, at: 0)
        if state.selectedTaskID == nil {
            state.selectedTaskID = task.id
        }
        return task
    }

    public static func toggleTask(_ state: inout PetState, id: UUID, now: Date, calendar: Calendar = .current) {
        guard let index = state.tasks.firstIndex(where: { $0.id == id }) else { return }
        state.tasks[index].isDone.toggle()
        let key = Stats.dayKey(for: now, calendar: calendar)
        var record = state.days[key] ?? DayRecord()
        if state.tasks[index].isDone {
            record.tasksDone += 1
            if state.selectedTaskID == id {
                state.selectedTaskID = state.tasks.first(where: { !$0.isDone })?.id
            }
        } else {
            record.tasksDone = max(0, record.tasksDone - 1)
        }
        state.days[key] = record
    }

    public static func deleteTask(_ state: inout PetState, id: UUID) {
        state.tasks.removeAll { $0.id == id }
        if state.selectedTaskID == id {
            state.selectedTaskID = state.tasks.first(where: { !$0.isDone })?.id
        }
    }

    // MARK: Presentation helpers

    public static func mood(of state: PetState) -> Mood {
        if state.isCarried { return .happy }
        if state.activity == .sleep || state.needs.energy < 30 { return .sleepy }
        if state.needs.satiety < 30 { return .hungry }
        if state.activity == .play { return .happy }
        if state.needs.boredom > 65 { return .bored }
        if state.needs.affection > 65 && state.needs.energy > 55 { return .happy }
        return .calm
    }

    /// Frame for the in-app scene. Walking, lying, stretching and skateboarding
    /// alternate two frames.
    public static func frame(for state: PetState, at now: Date) -> CatFrame {
        if state.isCarried { return .play }
        let elapsed = max(0, now.timeIntervalSince(state.activityStartedAt))
        switch state.activity {
        case .walk:
            return Int(elapsed / 0.3) % 2 == 0 ? .walk1 : .walk2
        case .lie:
            return Int(elapsed / 0.9) % 2 == 0 ? .lie1 : .lie2
        case .stretch:
            return Int(elapsed / 0.6) % 2 == 0 ? .stretch1 : .stretch2
        case .skate:
            return Int(elapsed / 0.35) % 2 == 0 ? .skate1 : .skate2
        default:
            return state.activity.frame
        }
    }

    /// Stable snapshot for widgets and Live Activities. No walking frames and
    /// no position, so the snapshot changes only on real changes.
    public static func makeSnapshot(from state: PetState, at now: Date, calendar: Calendar = .current) -> PetSnapshot {
        let currentMood = PetSimulation.mood(of: state)
        let snapshotFrame: CatFrame
        if state.isCarried {
            snapshotFrame = .play
        } else if state.activity == .walk {
            snapshotFrame = .walk1
        } else {
            snapshotFrame = state.activity.frame
        }

        var snapshotTimer: PetSnapshot.SnapshotTimer?
        if let timer = state.timer {
            snapshotTimer = PetSnapshot.SnapshotTimer(
                kind: timer.kind.rawValue,
                title: timer.kind.title,
                taskTitle: timer.taskTitle,
                startedAt: timer.startedAt,
                endsAt: timer.endsAt,
                isPaused: timer.isPaused,
                pausedRemaining: timer.pausedRemaining,
                totalSeconds: timer.totalSeconds
            )
        }

        return PetSnapshot(
            petName: state.petName,
            frame: snapshotFrame.rawValue,
            moodEmoji: currentMood.emoji,
            moodTitle: currentMood.title,
            activityTitle: state.isCarried ? "на руках" : state.activity.title,
            line: state.line,
            focusMinutesToday: Stats.todayFocusMinutes(state: state, now: now, calendar: calendar),
            pomodorosToday: Stats.todayPomodoros(state: state, now: now, calendar: calendar),
            tasksDoneToday: Stats.todayTasksDone(state: state, now: now, calendar: calendar),
            goalMinutes: state.goalMinutes,
            streakDays: Stats.streak(state: state, now: now, calendar: calendar),
            needs: state.needs,
            timer: snapshotTimer,
            updatedAt: now,
            look: state.look,
            scene: state.scene
        )
    }
}
