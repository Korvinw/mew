import Foundation
import Observation
import UIKit
import UserNotifications
import PetCore
import PetShared

/// App-side owner of the pet state. Ticks the simulation, saves it, keeps the
/// widget, the Live Activity and notifications in sync.
@MainActor
@Observable
final class PetEngine {
    static let shared = PetEngine()

    private(set) var state: PetState
    private(set) var now: Date

    private let repository = PetRepository()
    @ObservationIgnored private var lastSnapshot: PetSnapshot?
    @ObservationIgnored private var lastPersist: Date = .distantPast
    private let notificationID = "mewpet.timer"

    init(now: Date = Date()) {
        self.now = now
        self.state = PetState.fresh(now: now)
        var loaded = repository.loadState(now: now)
        _ = PetSimulation.catchUp(&loaded, to: now)
        self.state = loaded
        commit(loaded, now: now, force: true)
    }

    // MARK: - Derived values

    var todayFocusMinutes: Int {
        Stats.todayFocusMinutes(state: state, now: now)
    }

    var todayPomodoros: Int {
        Stats.todayPomodoros(state: state, now: now)
    }

    var todayTasksDone: Int {
        Stats.todayTasksDone(state: state, now: now)
    }

    var streakDays: Int {
        Stats.streak(state: state, now: now)
    }

    var mood: Mood {
        PetSimulation.mood(of: state)
    }

    var catFrame: CatFrame {
        PetSimulation.frame(for: state, at: now)
    }

    var selectedTask: TaskItem? {
        guard let id = state.selectedTaskID else { return nil }
        return state.tasks.first(where: { $0.id == id && !$0.isDone })
    }

    var visibleTasks: [TaskItem] {
        state.tasks.sorted { lhs, rhs in
            if lhs.isDone != rhs.isDone { return !lhs.isDone }
            return lhs.createdAt > rhs.createdAt
        }
    }

    // MARK: - Time

    func tick(now: Date = Date()) {
        self.now = now
        var next = state
        let events = PetSimulation.catchUp(&next, to: now)
        var timerCompleted = false
        for event in events {
            if case .timerCompleted = event {
                timerCompleted = true
            }
        }
        commit(next, now: now, force: timerCompleted)
        if timerCompleted {
            cancelTimerNotification()
            notifyHaptic(.success)
        }
    }

    func wake() {
        let date = Date()
        self.now = date
        // Reload from the shared store: widget buttons, controls, Live Activity
        // buttons and notification actions may have changed the pet meanwhile.
        var next = repository.loadState(now: date)
        var events = PetSimulation.catchUp(&next, to: date)
        events += PetSimulation.greetOnReturn(&next, now: date)
        var timerCompleted = false
        for event in events {
            if case .timerCompleted = event {
                timerCompleted = true
            }
        }
        commit(next, now: date, force: true)
        if timerCompleted {
            cancelTimerNotification()
        }
    }

    func persistNow() {
        state.lastSeenAt = Date()
        repository.saveState(state)
    }

    /// Saves the state, and when something visible changed, saves the
    /// snapshot and refreshes widgets and the Live Activity.
    private func commit(_ newState: PetState, now: Date, force: Bool) {
        state = newState
        if force || now.timeIntervalSince(lastPersist) >= 1.0 {
            repository.saveState(newState)
            lastPersist = now
        }
        let snapshot = PetSimulation.makeSnapshot(from: newState, at: now)
        var normalized = snapshot
        normalized.updatedAt = .distantPast
        var previous = lastSnapshot
        previous?.updatedAt = .distantPast
        if force || normalized != previous {
            lastSnapshot = snapshot
            repository.saveSnapshot(snapshot)
            let petName = newState.petName
            Task {
                await PetSystemBridge.sync(snapshot: snapshot, petName: petName)
            }
        }
    }

    private func perform(_ body: (inout PetState, Date) -> Void) {
        let date = Date()
        self.now = date
        var next = state
        body(&next, date)
        commit(next, now: date, force: true)
    }

    // MARK: - Actions

    func pet() {
        perform { next, now in
            _ = PetSimulation.petCat(&next, now: now)
        }
        lightHaptic()
        playSound(.purr)
    }

    func feed() {
        perform { next, now in
            _ = PetSimulation.feed(&next, now: now)
        }
        notifyHaptic(.success)
        playSound(.meow)
    }

    func play() {
        perform { next, now in
            _ = PetSimulation.playWithCat(&next, now: now)
        }
        lightHaptic()
        if state.activity == .play {
            playSound(.meowSoft)
        }
    }

    /// Makes the cat do one showcase activity for a short while.
    /// "Work" starts a focus session, because work exists only with a timer.
    func playActivity(_ activity: PetActivity) {
        if activity == .work {
            _ = startFocus()
            return
        }
        let canPlay = state.timer == nil && !state.isCarried
        perform { next, now in
            guard next.timer == nil, !next.isCarried else { return }
            var events: [PetEvent] = []
            let line = PetLines.forActivity(activity, rng: &next.rng)
            let duration: TimeInterval = activity == .sleep ? 45 : 9
            PetSimulation.setActivity(&next, activity, now: now, duration: duration, line: line, events: &events)
            next.needs.boredom = max(0, next.needs.boredom - 8)
            next.needs.affection = min(100, next.needs.affection + 3)
            next.cooldowns[activity.rawValue] = now.addingTimeInterval(45)
        }
        lightHaptic()
        guard canPlay else { return }
        switch activity {
        case .sleep: break
        case .lounger, .lie: playSound(.purr)
        default: playSound(.meow)
        }
    }

    func beginDrag() {
        guard !state.isCarried else { return }
        perform { next, now in
            _ = PetSimulation.beginDrag(&next, now: now)
        }
        lightHaptic()
    }

    func drag(toX x: Double) {
        var next = state
        PetSimulation.dragCat(&next, toX: x)
        state = next
    }

    func endDrag() {
        guard state.isCarried else { return }
        perform { next, now in
            _ = PetSimulation.endDrag(&next, now: now)
        }
    }

    // MARK: - Timer

    @discardableResult
    func startFocus(minutes: Int? = nil, taskID: UUID? = nil) -> Bool {
        guard state.timer == nil else { return false }
        let date = Date()
        self.now = date
        var next = state
        let mins = minutes ?? next.focusMinutes
        var task: TaskItem?
        if let taskID {
            task = next.tasks.first(where: { $0.id == taskID })
        } else if let selected = next.selectedTaskID {
            task = next.tasks.first(where: { $0.id == selected && !$0.isDone })
        }
        _ = PetSimulation.startFocus(
            &next,
            minutes: mins,
            taskID: task?.id,
            taskTitle: task?.title,
            now: date
        )
        commit(next, now: date, force: true)
        notifyHaptic(.success)
        scheduleTimerNotification(
            title: "Фокус завершён",
            body: "Котик гордится тобой. Пора отдохнуть!",
            in: Double(mins) * 60,
            category: NotificationCoordinator.focusDoneCategory
        )
        return true
    }

    @discardableResult
    func startBreak(minutes: Int? = nil) -> Bool {
        guard state.timer == nil else { return false }
        let date = Date()
        self.now = date
        var next = state
        let mins = minutes ?? next.breakMinutes
        _ = PetSimulation.startBreak(&next, minutes: mins, now: date)
        commit(next, now: date, force: true)
        notifyHaptic(.success)
        scheduleTimerNotification(
            title: "Перерыв закончен",
            body: "Отдохнули — и снова в бой!",
            in: Double(mins) * 60,
            category: nil
        )
        return true
    }

    /// Called from the "Начать перерыв" action on the "Фокус завершён"
    /// notification. Reads the freshest state from the shared store.
    func startBreakFromNotification() {
        let date = Date()
        self.now = date
        var next = repository.loadState(now: date)
        _ = PetSimulation.catchUp(&next, to: date)
        guard next.timer == nil else {
            commit(next, now: date, force: true)
            return
        }
        let mins = next.breakMinutes
        _ = PetSimulation.startBreak(&next, minutes: mins, now: date)
        commit(next, now: date, force: true)
        notifyHaptic(.success)
        scheduleTimerNotification(
            title: "Перерыв закончен",
            body: "Отдохнули — и снова в бой!",
            in: Double(mins) * 60,
            category: nil
        )
    }

    func togglePause() {
        guard state.timer != nil else { return }
        let date = Date()
        self.now = date
        var next = state
        _ = PetSimulation.togglePause(&next, now: date)
        commit(next, now: date, force: true)
        if let updated = next.timer {
            if updated.isPaused {
                cancelTimerNotification()
            } else {
                let title = updated.kind == .focus ? "Фокус завершён" : "Перерыв закончен"
                scheduleTimerNotification(
                    title: title,
                    body: "Таймер котика сработал.",
                    in: updated.remaining(at: date),
                    category: updated.kind == .focus ? NotificationCoordinator.focusDoneCategory : nil
                )
            }
        }
        lightHaptic()
    }

    func stopTimer() {
        guard state.timer != nil else { return }
        let date = Date()
        self.now = date
        var next = state
        _ = PetSimulation.stopTimer(&next, now: date)
        commit(next, now: date, force: true)
        cancelTimerNotification()
        lightHaptic()
    }

    // MARK: - Tasks

    func addTask(title: String) {
        perform { next, now in
            _ = PetSimulation.addTask(&next, title: title, now: now)
        }
        lightHaptic()
    }

    func toggleTask(_ id: UUID) {
        perform { next, now in
            PetSimulation.toggleTask(&next, id: id, now: now)
        }
        lightHaptic()
    }

    func deleteTask(_ id: UUID) {
        perform { next, _ in
            PetSimulation.deleteTask(&next, id: id)
        }
    }

    func selectTask(_ id: UUID) {
        var next = state
        if let task = next.tasks.first(where: { $0.id == id }), !task.isDone {
            next.selectedTaskID = next.selectedTaskID == id ? nil : id
        }
        state = next
        repository.saveState(next)
        lightHaptic()
    }

    // MARK: - Settings

    func renamePet(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = trimmed.isEmpty ? "Мотя" : String(trimmed.prefix(16))
        perform { next, _ in
            next.petName = value
        }
    }

    func setGoalMinutes(_ minutes: Int) {
        perform { next, _ in
            next.goalMinutes = min(480, max(30, minutes))
        }
    }

    func setFocusMinutes(_ minutes: Int) {
        perform { next, _ in
            next.focusMinutes = min(90, max(5, minutes))
        }
    }

    func setBreakMinutes(_ minutes: Int) {
        perform { next, _ in
            next.breakMinutes = min(30, max(1, minutes))
        }
    }

    func setQuietHours(_ enabled: Bool) {
        perform { next, _ in
            next.quietHoursEnabled = enabled
        }
    }

    func setHaptics(_ enabled: Bool) {
        perform { next, _ in
            next.hapticsEnabled = enabled
        }
    }

    func setSound(_ enabled: Bool) {
        perform { next, _ in
            next.soundEnabled = enabled
        }
        if enabled {
            playSound(.meowSoft)
        }
    }

    // MARK: - Look and scene

    func setGender(_ gender: CatGender) {
        perform { next, _ in next.look.gender = gender }
        lightHaptic()
    }

    func setCoat(_ coat: CatCoat) {
        perform { next, _ in next.look.coat = coat }
        lightHaptic()
    }

    func setOutfit(_ outfit: CatOutfit) {
        perform { next, _ in next.look.outfit = outfit }
        lightHaptic()
    }

    func setHeadwear(_ headwear: CatHeadwear) {
        perform { next, _ in next.look.headwear = headwear }
        lightHaptic()
    }

    func setEyewear(_ eyewear: CatEyewear) {
        perform { next, _ in next.look.eyewear = eyewear }
        lightHaptic()
    }

    func setScene(_ scene: PetScene) {
        perform { next, _ in next.scene = scene }
        lightHaptic()
    }

    // MARK: - Feedback

    private enum PetSound {
        case meow, meowSoft, purr
    }

    private func playSound(_ sound: PetSound) {
        guard state.soundEnabled else { return }
        switch sound {
        case .meow: SoundPlayer.shared.meow()
        case .meowSoft: SoundPlayer.shared.meowSoft()
        case .purr: SoundPlayer.shared.purr()
        }
    }

    private func notifyHaptic(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        guard state.hapticsEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }

    private func lightHaptic() {
        guard state.hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    // MARK: - Local notifications

    private func scheduleTimerNotification(title: String, body: String, in seconds: TimeInterval, category: String?) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [notificationID])
        guard seconds > 1 else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        if let category {
            content.categoryIdentifier = category
        }
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, seconds), repeats: false)
        let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
        Task {
            let center = UNUserNotificationCenter.current()
            let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
            guard granted else { return }
            try? await center.add(request)
        }
    }

    private func cancelTimerNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
    }
}
