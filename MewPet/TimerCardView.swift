import SwiftUI
import PetCore
import PetShared

struct TimerCardView: View {
    @Environment(PetEngine.self) private var engine

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "timer")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Mew.orange)
                Text("Фокус")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(Mew.ink)
                Spacer()
                Text(footerText)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Mew.muted)
            }

            if let timer = engine.state.timer {
                runningContent(timer)
            } else {
                startContent
            }
        }
        .mewCard(padding: 16)
    }

    private var footerText: String {
        if let timer = engine.state.timer {
            return timer.isPaused ? "Пауза" : "Идёт"
        }
        return "Сегодня \(engine.todayFocusMinutes) мин"
    }

    private var startContent: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button {
                    engine.startFocus()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill")
                        Text("Фокус \(engine.state.focusMinutes) мин")
                    }
                }
                .buttonStyle(MewPrimaryButtonStyle(height: 44))

                Button {
                    engine.startBreak()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "cup.and.saucer.fill")
                        Text("Перерыв \(engine.state.breakMinutes) мин")
                    }
                }
                .buttonStyle(MewSoftButtonStyle(height: 44))
            }

            if let task = engine.selectedTask {
                HStack(spacing: 6) {
                    Image(systemName: "target")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Mew.orange)
                    Text("Задача: \(task.title)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Mew.muted)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
            } else {
                Text("Выбери задачу ниже — котик будет работать вместе с тобой.")
                    .font(.system(size: 12))
                    .foregroundStyle(Mew.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func runningContent(_ timer: FocusTimer) -> some View {
        VStack(spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(timer.kind.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Mew.ink)
                    if let title = timer.taskTitle, !title.isEmpty {
                        Text(title)
                            .font(.system(size: 12))
                            .foregroundStyle(Mew.muted)
                            .lineLimit(1)
                    } else {
                        Text(timer.kind == .focus ? "Котик работает рядом" : "Котик отдыхает рядом")
                            .font(.system(size: 12))
                            .foregroundStyle(Mew.muted)
                    }
                }
                Spacer()
                Text(PetFormat.clock(timer.remaining(at: engine.now)))
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(timer.kind == .focus ? Mew.orange : Mew.green)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Mew.line)
                    Capsule()
                        .fill(timer.kind == .focus ? Mew.orange : Mew.green)
                        .frame(width: max(8, geo.size.width * CGFloat(min(1, max(0, timer.progress(at: engine.now))))))
                }
            }
            .frame(height: 8)

            HStack(spacing: 10) {
                Button {
                    engine.togglePause()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: timer.isPaused ? "play.fill" : "pause.fill")
                        Text(timer.isPaused ? "Продолжить" : "Пауза")
                    }
                }
                .buttonStyle(MewSoftButtonStyle(height: 42))

                Button {
                    engine.stopTimer()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "stop.fill")
                        Text("Завершить")
                    }
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "C0453E"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(Color(hex: "FBE3E3"), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
