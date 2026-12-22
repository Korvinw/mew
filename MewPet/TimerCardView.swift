import SwiftUI
import PetCore
import PetShared

struct TimerCardView: View {
    @Environment(PetEngine.self) private var engine

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Фокус", systemImage: "timer")
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                Spacer()
                Text(footerText)
                    .font(.caption)
                    .foregroundStyle(AppTheme.muted)
            }

            if let timer = engine.state.timer {
                runningContent(timer)
            } else {
                startContent
            }
        }
        .padding(16)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(AppTheme.ink.opacity(0.06), lineWidth: 1)
        )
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
                    Label("Фокус \(engine.state.focusMinutes) мин", systemImage: "play.fill")
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)

                Button {
                    engine.startBreak()
                } label: {
                    Label("Перерыв \(engine.state.breakMinutes) мин", systemImage: "cup.and.saucer.fill")
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(AppTheme.accentSoft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(AppTheme.ink)
                }
                .buttonStyle(.plain)
            }

            if let task = engine.selectedTask {
                HStack(spacing: 6) {
                    Image(systemName: "target")
                        .font(.caption)
                    Text("Задача: \(task.title)")
                        .font(.caption)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(AppTheme.muted)
            } else {
                Text("Выбери задачу ниже — котик будет работать вместе с тобой.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func runningContent(_ timer: FocusTimer) -> some View {
        VStack(spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(timer.kind.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.ink)
                    if let title = timer.taskTitle, !title.isEmpty {
                        Text(title)
                            .font(.caption)
                            .foregroundStyle(AppTheme.muted)
                            .lineLimit(1)
                    } else {
                        Text(timer.kind == .focus ? "Котик работает рядом" : "Котик отдыхает рядом")
                            .font(.caption)
                            .foregroundStyle(AppTheme.muted)
                    }
                }
                Spacer()
                Text(PetFormat.clock(timer.remaining(at: engine.now)))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(timer.kind == .focus ? AppTheme.ink : AppTheme.green)
            }

            ProgressView(value: timer.progress(at: engine.now), total: 1)
                .tint(timer.kind == .focus ? AppTheme.accent : AppTheme.green)

            HStack(spacing: 10) {
                Button {
                    engine.togglePause()
                } label: {
                    Label(timer.isPaused ? "Продолжить" : "Пауза", systemImage: timer.isPaused ? "play.fill" : "pause.fill")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(AppTheme.accentSoft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(AppTheme.ink)
                }
                .buttonStyle(.plain)

                Button {
                    engine.stopTimer()
                } label: {
                    Label("Завершить", systemImage: "stop.fill")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(Color(hex: "FBE3E3"), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(Color(hex: "C0453E"))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
