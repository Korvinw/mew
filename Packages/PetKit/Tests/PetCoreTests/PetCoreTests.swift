import XCTest
@testable import PetCore

final class PetCoreTests: XCTestCase {
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC") ?? .current
        return cal
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        return calendar.date(from: components) ?? Date()
    }

    // MARK: Fresh state

    func testFreshStateDefaults() {
        let now = date(2026, 3, 10, 10, 0)
        let state = PetState.fresh(now: now)
        XCTAssertEqual(state.activity, .sit)
        XCTAssertNil(state.timer)
        XCTAssertTrue(state.tasks.isEmpty)
        XCTAssertEqual(state.goalMinutes, 120)
        XCTAssertEqual(state.focusMinutes, 25)
        XCTAssertEqual(state.breakMinutes, 5)
        XCTAssertEqual(state.needs.energy, 80)
        XCTAssertFalse(state.isCarried)
    }

    // MARK: Focus timer

    func testFocusTimerCompletesAndCountsPomodoro() {
        let start = date(2026, 3, 10, 10, 0)
        var state = PetState.fresh(now: start)
        _ = PetSimulation.startFocus(&state, minutes: 25, taskID: nil, taskTitle: "Отчёт", now: start)
        XCTAssertEqual(state.activity, .work)
        XCTAssertNotNil(state.timer)

        let events = PetSimulation.catchUp(&state, to: start.addingTimeInterval(25 * 60 + 1), calendar: calendar)

        XCTAssertNil(state.timer)
        XCTAssertTrue(events.contains(.timerCompleted(.focus)))
        XCTAssertEqual(state.activity, .play)
        let record = Stats.record(for: start, in: state, calendar: calendar)
        XCTAssertEqual(record.pomodoros, 1)
        XCTAssertEqual(record.focusMinutes, 25)
    }

    func testBreakTimerCompletesWithoutPomodoro() {
        let start = date(2026, 3, 10, 10, 0)
        var state = PetState.fresh(now: start)
        _ = PetSimulation.startBreak(&state, minutes: 5, now: start)
        XCTAssertEqual(state.activity, .sit)

        let events = PetSimulation.catchUp(&state, to: start.addingTimeInterval(6 * 60), calendar: calendar)

        XCTAssertNil(state.timer)
        XCTAssertTrue(events.contains(.timerCompleted(.shortBreak)))
        XCTAssertEqual(Stats.todayPomodoros(state: state, now: start, calendar: calendar), 0)
        XCTAssertEqual(Stats.todayFocusMinutes(state: state, now: start, calendar: calendar), 0)
    }

    func testPauseStopsTimerUntilResumed() {
        let start = date(2026, 3, 10, 10, 0)
        var state = PetState.fresh(now: start)
        _ = PetSimulation.startFocus(&state, minutes: 25, taskID: nil, taskTitle: nil, now: start)

        let pauseAt = start.addingTimeInterval(5 * 60)
        PetSimulation.catchUp(&state, to: pauseAt, calendar: calendar)
        _ = PetSimulation.togglePause(&state, now: pauseAt)
        XCTAssertTrue(state.timer?.isPaused ?? false)

        PetSimulation.catchUp(&state, to: start.addingTimeInterval(40 * 60), calendar: calendar)
        XCTAssertNotNil(state.timer)
        XCTAssertTrue(state.timer?.isPaused ?? false)

        let remaining = state.timer?.remaining(at: start.addingTimeInterval(40 * 60)) ?? 0
        XCTAssertEqual(remaining, 20 * 60, accuracy: 2)

        _ = PetSimulation.togglePause(&state, now: start.addingTimeInterval(40 * 60))
        XCTAssertFalse(state.timer?.isPaused ?? true)

        PetSimulation.catchUp(&state, to: start.addingTimeInterval(61 * 60), calendar: calendar)
        XCTAssertNil(state.timer)
        XCTAssertEqual(Stats.todayPomodoros(state: state, now: start, calendar: calendar), 1)
    }

    func testStopTimerCountsElapsedTimeWithoutPomodoro() {
        let start = date(2026, 3, 10, 10, 0)
        var state = PetState.fresh(now: start)
        _ = PetSimulation.startFocus(&state, minutes: 25, taskID: nil, taskTitle: nil, now: start)

        let stopAt = start.addingTimeInterval(10 * 60)
        PetSimulation.catchUp(&state, to: stopAt, calendar: calendar)
        _ = PetSimulation.stopTimer(&state, now: stopAt, calendar: calendar)

        XCTAssertNil(state.timer)
        let record = Stats.record(for: start, in: state, calendar: calendar)
        XCTAssertEqual(record.pomodoros, 0)
        XCTAssertEqual(record.focusMinutes, 9, accuracyUnit: 1)
    }

    func testOfflineCatchUpFinishesTimer() {
        let start = date(2026, 3, 10, 10, 0)
        var state = PetState.fresh(now: start)
        _ = PetSimulation.startFocus(&state, minutes: 25, taskID: nil, taskTitle: nil, now: start)

        PetSimulation.catchUp(&state, to: start.addingTimeInterval(3 * 3600), calendar: calendar)

        XCTAssertNil(state.timer)
        XCTAssertEqual(Stats.todayPomodoros(state: state, now: start, calendar: calendar), 1)
        let snapshot = PetSimulation.makeSnapshot(from: state, at: start.addingTimeInterval(3 * 3600), calendar: calendar)
        XCTAssertNil(snapshot.timer)
    }

    func testRuleKeepsCatWorkingDuringFocusEvenWhenTired() {
        let start = date(2026, 3, 10, 10, 0)
        var state = PetState.fresh(now: start)
        _ = PetSimulation.startFocus(&state, minutes: 25, taskID: nil, taskTitle: nil, now: start)
        PetSimulation.catchUp(&state, to: start.addingTimeInterval(10 * 60), calendar: calendar)
        XCTAssertEqual(state.activity, .work)

        state.needs.energy = 5
        var events: [PetEvent] = []
        var rng = state.rng
        let choice = SkillPlanner.choose(state: state, now: start.addingTimeInterval(10 * 60), calendar: calendar, rng: &rng)
        XCTAssertNotEqual(choice.skill, .sleep, "The focus rule must block sleep in the planner.")

        PetSimulation.decideNext(&state, now: start.addingTimeInterval(10 * 60), calendar: calendar, events: &events)
        XCTAssertEqual(state.activity, .work, "The running focus timer keeps the cat working.")
    }

    // MARK: Long offline gap

    func testEightHoursAwayKeepsNeedsInRange() {
        let start = date(2026, 3, 10, 9, 0)
        var state = PetState.fresh(now: start)

        PetSimulation.catchUp(&state, to: start.addingTimeInterval(8 * 3600), calendar: calendar)

        XCTAssertGreaterThanOrEqual(state.needs.energy, 0)
        XCTAssertLessThanOrEqual(state.needs.energy, 100)
        XCTAssertGreaterThanOrEqual(state.needs.satiety, 0)
        XCTAssertLessThanOrEqual(state.needs.satiety, 100)
        XCTAssertGreaterThanOrEqual(state.needs.boredom, 0)
        XCTAssertLessThanOrEqual(state.needs.boredom, 100)
        XCTAssertGreaterThanOrEqual(state.needs.affection, 0)
        XCTAssertLessThanOrEqual(state.needs.affection, 100)
        XCTAssertNil(state.timer)
    }

    func testSevenDayGapIsCapped() {
        let start = date(2026, 3, 1, 9, 0)
        var state = PetState.fresh(now: start)
        let end = start.addingTimeInterval(30 * 24 * 3600)

        PetSimulation.catchUp(&state, to: end, calendar: calendar)

        XCTAssertEqual(state.lastTickAt, end)
        XCTAssertEqual(state.positionX, min(0.92, max(0.08, state.positionX)))
    }

    // MARK: Skills

    func testHungryCatChoosesEat() {
        let now = date(2026, 3, 10, 12, 0)
        var state = PetState.fresh(now: now)
        state.needs = Needs(energy: 80, satiety: 10, boredom: 10, affection: 60)
        state.activity = .sit
        state.activityEndsAt = now
        state.cooldowns = [:]

        var events: [PetEvent] = []
        PetSimulation.decideNext(&state, now: now, calendar: calendar, events: &events)

        XCTAssertEqual(state.activity, .eat)
        XCTAssertGreaterThan(state.needs.satiety, 30)
    }

    func testVeryTiredCatFallsAsleep() {
        let now = date(2026, 3, 10, 12, 0)
        var state = PetState.fresh(now: now)
        state.needs = Needs(energy: 8, satiety: 80, boredom: 10, affection: 60)
        state.activity = .sit
        state.activityEndsAt = now
        state.cooldowns = [:]

        var events: [PetEvent] = []
        PetSimulation.decideNext(&state, now: now, calendar: calendar, events: &events)

        XCTAssertEqual(state.activity, .sleep)
        XCTAssertNil(state.activityEndsAt)
    }

    func testQuietHoursDisablePlay() {
        let night = date(2026, 3, 10, 1, 0)
        var state = PetState.fresh(now: night)
        state.quietHoursEnabled = true
        state.needs = Needs(energy: 90, satiety: 80, boredom: 95, affection: 20)
        state.cooldowns = [:]

        for _ in 0..<20 {
            var rng = state.rng
            let choice = SkillPlanner.choose(state: state, now: night, calendar: calendar, rng: &rng)
            state.rng = rng
            XCTAssertNotEqual(choice.activity, .play)
        }
    }

    // MARK: Interactions

    func testPetAndFeed() {
        let now = date(2026, 3, 10, 12, 0)
        var state = PetState.fresh(now: now)
        state.activity = .sit
        state.activityEndsAt = now.addingTimeInterval(5)

        _ = PetSimulation.petCat(&state, now: now)
        XCTAssertEqual(state.totalPets, 1)
        XCTAssertEqual(state.activity, .play)
        XCTAssertEqual(state.needs.affection, 68, accuracy: 0.01)

        let satietyBefore = state.needs.satiety
        _ = PetSimulation.feed(&state, now: now)
        XCTAssertEqual(state.totalFeeds, 1)
        XCTAssertEqual(state.activity, .eat)
        XCTAssertEqual(state.needs.satiety, min(100, satietyBefore + 40), accuracy: 0.01)
    }

    func testDragAndDrop() {
        let now = date(2026, 3, 10, 12, 0)
        var state = PetState.fresh(now: now)

        _ = PetSimulation.beginDrag(&state, now: now)
        XCTAssertTrue(state.isCarried)
        PetSimulation.dragCat(&state, toX: 0.3)
        XCTAssertEqual(state.positionX, 0.3, accuracy: 0.001)
        let frame = PetSimulation.frame(for: state, at: now)
        XCTAssertEqual(frame, .play)

        _ = PetSimulation.endDrag(&state, now: now)
        XCTAssertFalse(state.isCarried)
        XCTAssertEqual(state.activity, .sit)
    }

    // MARK: Tasks

    func testTaskLifecycle() {
        let now = date(2026, 3, 10, 12, 0)
        var state = PetState.fresh(now: now)

        let first = PetSimulation.addTask(&state, title: "  Сделать отчёт  ", now: now)
        let second = PetSimulation.addTask(&state, title: "Позвонить", now: now)
        XCTAssertEqual(first?.title, "Сделать отчёт")
        XCTAssertEqual(state.tasks.count, 2)
        XCTAssertEqual(state.selectedTaskID, first?.id, "The first task is selected automatically.")
        XCTAssertNil(PetSimulation.addTask(&state, title: "   ", now: now))

        if let id = first?.id {
            PetSimulation.toggleTask(&state, id: id, now: now, calendar: calendar)
            XCTAssertEqual(state.tasks.first(where: { $0.id == id })?.isDone, true)
            XCTAssertEqual(Stats.todayTasksDone(state: state, now: now, calendar: calendar), 1)
            XCTAssertEqual(state.selectedTaskID, second?.id, "Selection moves to the next open task.")
        }

        if let id = second?.id {
            PetSimulation.deleteTask(&state, id: id)
            XCTAssertEqual(state.tasks.count, 1)
            XCTAssertNil(state.selectedTaskID, "No open tasks left.")
        }
    }

    // MARK: Stats

    func testStreakCountsConsecutiveDays() {
        let now = date(2026, 3, 10, 12, 0)
        var state = PetState.fresh(now: now)
        state.days = [
            Stats.dayKey(for: date(2026, 3, 8, 12, 0), calendar: calendar): DayRecord(focusSeconds: 100 * 60, pomodoros: 4, tasksDone: 0),
            Stats.dayKey(for: date(2026, 3, 9, 12, 0), calendar: calendar): DayRecord(focusSeconds: 100 * 60, pomodoros: 4, tasksDone: 0),
            Stats.dayKey(for: date(2026, 3, 10, 12, 0), calendar: calendar): DayRecord(focusSeconds: 95 * 60, pomodoros: 4, tasksDone: 0)
        ]
        XCTAssertEqual(Stats.streak(state: state, now: now, calendar: calendar), 3)

        state.days[Stats.dayKey(for: date(2026, 3, 10, 12, 0), calendar: calendar)] = DayRecord(focusSeconds: 30 * 60, pomodoros: 1, tasksDone: 0)
        XCTAssertEqual(Stats.streak(state: state, now: now, calendar: calendar), 2, "Today below the threshold: streak comes from yesterday.")
    }

    func testWeekHasSevenBarsEndingToday() {
        let now = date(2026, 3, 10, 12, 0)
        var state = PetState.fresh(now: now)
        state.days[Stats.dayKey(for: now, calendar: calendar)] = DayRecord(focusSeconds: 50 * 60, pomodoros: 2, tasksDone: 1)

        let bars = Stats.week(state: state, now: now, calendar: calendar)
        XCTAssertEqual(bars.count, 7)
        XCTAssertTrue(bars.last?.isToday ?? false)
        XCTAssertEqual(bars.last?.minutes, 50)
    }

    // MARK: Snapshot and persistence

    func testSnapshotWithRunningTimer() {
        let start = date(2026, 3, 10, 10, 0)
        var state = PetState.fresh(now: start)
        _ = PetSimulation.startFocus(&state, minutes: 25, taskID: nil, taskTitle: "Отчёт", now: start)

        let snapshot = PetSimulation.makeSnapshot(from: state, at: start.addingTimeInterval(60), calendar: calendar)

        XCTAssertEqual(snapshot.frame, CatFrame.work.rawValue)
        XCTAssertNotNil(snapshot.timer)
        XCTAssertEqual(snapshot.timer?.title, "Фокус")
        XCTAssertEqual(snapshot.timer?.taskTitle, "Отчёт")
        XCTAssertNotNil(snapshot.timerRange)
        XCTAssertEqual(snapshot.petName, state.petName)
    }

    func testSnapshotIsStableWhileWalking() {
        let start = date(2026, 3, 10, 10, 0)
        var state = PetState.fresh(now: start)
        state.activity = .walk
        state.activityStartedAt = start

        let snapshot = PetSimulation.makeSnapshot(from: state, at: start.addingTimeInterval(1.0), calendar: calendar)
        XCTAssertEqual(snapshot.frame, CatFrame.walk1.rawValue)

        let inAppFrameLater = PetSimulation.frame(for: state, at: start.addingTimeInterval(0.5))
        XCTAssertEqual(inAppFrameLater, .walk2)
    }

    func testRepositoryRoundTrip() {
        let suite = "mewpet.tests.\(UUID().uuidString)"
        let repository = PetRepository(suiteName: suite)
        defer {
            UserDefaults(suiteName: suite)?.removePersistentDomain(forName: suite)
        }
        let now = date(2026, 3, 10, 10, 0)
        var state = PetState.fresh(now: now)
        _ = PetSimulation.addTask(&state, title: "Задача", now: now)
        _ = PetSimulation.startFocus(&state, minutes: 25, taskID: state.selectedTaskID, taskTitle: nil, now: now)
        repository.saveState(state)

        let loaded = repository.loadState(now: now)
        XCTAssertEqual(loaded, state)

        let snapshot = PetSimulation.makeSnapshot(from: state, at: now, calendar: calendar)
        repository.saveSnapshot(snapshot)
        XCTAssertEqual(repository.loadSnapshot(now: now), snapshot)
    }

    func testPetStateDecodesOlderSaveWithMissingFields() throws {
        let json = """
        {"petName":"Тест","activity":"sit","lastTickAt":0}
        """
        let data = Data(json.utf8)
        let state = try JSONDecoder().decode(PetState.self, from: data)
        XCTAssertEqual(state.petName, "Тест")
        XCTAssertEqual(state.goalMinutes, 120)
        XCTAssertEqual(state.activity, .sit)
        XCTAssertTrue(state.tasks.isEmpty)
        XCTAssertEqual(state.look, .standard)
        XCTAssertEqual(state.scene, .cozy)
    }

    // MARK: Look, scene and winter games

    func testLookAndSceneSurviveSnapshotAndSave() throws {
        let now = date(2026, 12, 20, 12, 0)
        var state = PetState.fresh(now: now)
        state.look = CatLook(coat: .charcoal, outfit: .scarf, headwear: .santa, eyewear: .round, gender: .girl)
        state.scene = .newyear

        let snapshot = PetSimulation.makeSnapshot(from: state, at: now, calendar: calendar)
        XCTAssertEqual(snapshot.look, state.look)
        XCTAssertEqual(snapshot.scene, .newyear)

        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(PetSnapshot.self, from: data)
        XCTAssertEqual(decoded, snapshot)
    }

    func testOldSnapshotWithoutLookDecodesToDefault() throws {
        let json = """
        {"petName":"Тест","frame":"sit","line":"Мяу!","focusMinutesToday":10,"pomodorosToday":1,"tasksDoneToday":0,"goalMinutes":120,"streakDays":0,"needs":{"energy":80,"satiety":75,"boredom":25,"affection":60},"updatedAt":0}
        """
        let snapshot = try JSONDecoder().decode(PetSnapshot.self, from: Data(json.utf8))
        XCTAssertEqual(snapshot.petName, "Тест")
        XCTAssertEqual(snapshot.look, .standard)
        XCTAssertEqual(snapshot.scene, .cozy)
    }

    func testWinterSeasonDependsOnMonthAndScene() {
        let december = date(2026, 12, 20, 12, 0)
        let july = date(2026, 7, 20, 12, 0)
        var state = PetState.fresh(now: july)
        XCTAssertTrue(SkillPlanner.isWinterSeason(state: state, now: december, calendar: calendar))
        XCTAssertFalse(SkillPlanner.isWinterSeason(state: state, now: july, calendar: calendar))
        state.scene = .snow
        XCTAssertTrue(SkillPlanner.isWinterSeason(state: state, now: july, calendar: calendar))
    }

    func testCatPlaysWinterGamesInWinterScene() {
        let start = date(2026, 12, 20, 12, 0)
        var state = PetState.fresh(now: start)
        state.scene = .newyear
        state.activity = .sit
        var sawWinter = false
        var now = start
        for _ in 0..<60 {
            now = now.addingTimeInterval(12)
            state.needs = Needs(energy: 92, satiety: 90, boredom: 82, affection: 80)
            state.cooldowns = [:]
            var events: [PetEvent] = []
            PetSimulation.decideNext(&state, now: now, calendar: calendar, events: &events)
            if state.activity.isWinter {
                sawWinter = true
                break
            }
        }
        XCTAssertTrue(sawWinter, "In a winter scene the cat should do winter activities.")
    }

    func testSnapshotWithWinterFrameMapsToPose() {
        let now = date(2026, 12, 20, 12, 0)
        var state = PetState.fresh(now: now)
        state.activity = .snowball
        state.activityStartedAt = now
        let snapshot = PetSimulation.makeSnapshot(from: state, at: now, calendar: calendar)
        XCTAssertEqual(snapshot.frame, CatFrame.snowball.rawValue)
        XCTAssertEqual(snapshot.activityTitle, "кидается снежками")
    }

    // MARK: - Seasonal sets from data, new frames and sound

    func testSeasonalSkillSetsComeFromData() {
        XCTAssertEqual(SeasonalSkills.all.map { $0.id }, ["snow", "tree"])
        let snow = SeasonalSkills.set(.snow)
        XCTAssertEqual(snow?.months, [12, 1, 2])
        XCTAssertEqual(snow?.activities.map { $0.activity }, [.catchSnow, .snowball, .shakeSnow, .warmPaws])
        let tree = SeasonalSkills.set(.tree)
        XCTAssertEqual(tree?.months, [12, 1])
        XCTAssertEqual(tree?.activities.map { $0.activity }, [.decorateTree, .garland, .gift])
        XCTAssertTrue(SeasonalSkills.all.flatMap { $0.activities }.allSatisfy { !$0.lines.isEmpty })
        XCTAssertEqual(SkillBook.definition(.snow).title, "Снежные забавы")
        XCTAssertEqual(SkillBook.definition(.tree).title, "Ёлка и подарки")
    }

    func testSeasonalSkillSetsFollowMonthAndScene() {
        let december = date(2026, 12, 20, 12, 0)
        let july = date(2026, 7, 20, 12, 0)
        var state = PetState.fresh(now: july)
        XCTAssertEqual(SeasonalSkills.active(state: state, now: december, calendar: calendar).map { $0.id }, ["snow", "tree"])
        XCTAssertTrue(SeasonalSkills.active(state: state, now: july, calendar: calendar).isEmpty)
        state.scene = .snow
        XCTAssertEqual(SeasonalSkills.active(state: state, now: july, calendar: calendar).map { $0.id }, ["snow"])
        state.scene = .newyear
        XCTAssertEqual(SeasonalSkills.active(state: state, now: july, calendar: calendar).map { $0.id }, ["tree"])
    }

    func testNewYearSceneBringsOnlyTheTreeSetInJuly() {
        let start = date(2026, 7, 20, 12, 0)
        var state = PetState.fresh(now: start)
        state.scene = .newyear
        var sawTree = false
        var sawSnow = false
        var now = start
        for _ in 0..<80 {
            now = now.addingTimeInterval(12)
            state.needs = Needs(energy: 92, satiety: 90, boredom: 82, affection: 80)
            state.cooldowns = [:]
            var events: [PetEvent] = []
            PetSimulation.decideNext(&state, now: now, calendar: calendar, events: &events)
            switch state.activity {
            case .decorateTree, .garland, .gift: sawTree = true
            case .catchSnow, .snowball, .shakeSnow, .warmPaws: sawSnow = true
            default: break
            }
            if sawTree { break }
        }
        XCTAssertTrue(sawTree, "The New Year scene should bring the tree skill set in July.")
        XCTAssertFalse(sawSnow, "The snow set is out of season in July.")
    }

    func testNewActivityFramesAlternate() {
        let start = date(2026, 3, 10, 12, 0)
        var state = PetState.fresh(now: start)
        state.activityStartedAt = start
        state.activity = .lie
        XCTAssertEqual(PetSimulation.frame(for: state, at: start), .lie1)
        XCTAssertEqual(PetSimulation.frame(for: state, at: start.addingTimeInterval(1.0)), .lie2)
        state.activity = .stretch
        XCTAssertEqual(PetSimulation.frame(for: state, at: start), .stretch1)
        XCTAssertEqual(PetSimulation.frame(for: state, at: start.addingTimeInterval(0.7)), .stretch2)
        state.activity = .skate
        XCTAssertEqual(PetSimulation.frame(for: state, at: start), .skate1)
        XCTAssertEqual(PetSimulation.frame(for: state, at: start.addingTimeInterval(0.4)), .skate2)
        let snapshot = PetSimulation.makeSnapshot(from: state, at: start, calendar: calendar)
        XCTAssertEqual(snapshot.frame, CatFrame.skate1.rawValue)
        XCTAssertEqual(snapshot.activityTitle, "едет на скейте")
    }

    func testNewActivityTitles() {
        XCTAssertEqual(PetActivity.lie.title, "лежит")
        XCTAssertEqual(PetActivity.stretch.title, "потягивается")
        XCTAssertEqual(PetActivity.skate.title, "едет на скейте")
        XCTAssertFalse(PetActivity.skate.isWinter)
        XCTAssertFalse(PetActivity.lie.isWinter)
    }

    func testSoundSettingDefaultsOnAndSurvivesSave() throws {
        let old = try JSONDecoder().decode(PetState.self, from: Data("{}".utf8))
        XCTAssertTrue(old.soundEnabled)
        var state = PetState.fresh(now: date(2026, 3, 10, 12, 0))
        XCTAssertTrue(state.soundEnabled)
        state.soundEnabled = false
        let data = try JSONEncoder().encode(state)
        let decoded = try JSONDecoder().decode(PetState.self, from: data)
        XCTAssertFalse(decoded.soundEnabled)
    }

    // MARK: - Manual nap from the activities tab

    func testManualNapEndsOnTime() {
        let start = date(2026, 3, 10, 12, 0)
        var state = PetState.fresh(now: start)
        state.needs.energy = 30
        var events: [PetEvent] = []
        PetSimulation.setActivity(&state, .sleep, now: start, duration: 45, line: "Z-z-z...", events: &events)
        XCTAssertEqual(state.activity, .sleep)

        _ = PetSimulation.catchUp(&state, to: start.addingTimeInterval(40), calendar: calendar)
        XCTAssertEqual(state.activity, .sleep)

        _ = PetSimulation.catchUp(&state, to: start.addingTimeInterval(50), calendar: calendar)
        XCTAssertNotEqual(state.activity, .sleep)
    }

    func testNaturalSleepHasNoEndTime() {
        let start = date(2026, 3, 10, 23, 30)
        var state = PetState.fresh(now: start)
        state.needs.energy = 5
        state.activity = .sit
        state.activityEndsAt = start
        var events: [PetEvent] = []
        PetSimulation.decideNext(&state, now: start, calendar: calendar, events: &events)
        XCTAssertEqual(state.activity, .sleep)
        XCTAssertNil(state.activityEndsAt)
    }
}

private func XCTAssertEqual(_ value: Int, _ expected: Int, accuracyUnit: Int, file: StaticString = #filePath, line: UInt = #line) {
    XCTAssertTrue(abs(value - expected) <= accuracyUnit, "Expected \(expected) ± \(accuracyUnit), got \(value)", file: file, line: line)
}
