import SwiftUI
import WidgetKit
import AppIntents
import PetCore
import PetShared

// MARK: - Widget

struct PetHomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: petWidgetKind, provider: PetTimelineProvider()) { entry in
            PetWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Котик")
        .description("Котик рядом: настроение, фокус и быстрые действия.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

struct PetWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PetEntry

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                SmallPetWidgetView(snapshot: entry.snapshot)
            case .systemMedium:
                MediumPetWidgetView(snapshot: entry.snapshot)
            case .accessoryCircular:
                AccessoryCircularPetView(snapshot: entry.snapshot)
            case .accessoryRectangular:
                AccessoryRectangularPetView(snapshot: entry.snapshot)
            default:
                SmallPetWidgetView(snapshot: entry.snapshot)
            }
        }
        .containerBackground(for: .widget) {
            if family == .systemSmall || family == .systemMedium {
                WidgetBackdrop()
            } else {
                Color.clear
            }
        }
    }
}

struct WidgetBackdrop: View {
    var body: some View {
        LinearGradient(
            colors: [AppTheme.wallTop, AppTheme.accentSoft],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Shared helpers

private func timerFrame(_ snapshot: PetSnapshot) -> CatFrame {
    CatFrame(rawValue: snapshot.frame) ?? .sit
}

@ViewBuilder
private func countdownText(_ timer: PetSnapshot.SnapshotTimer, snapshot: PetSnapshot) -> some View {
    if timer.isPaused {
        Text(PetFormat.clock(timer.pausedRemaining ?? 0))
            .monospacedDigit()
    } else if let range = snapshot.timerRange {
        Text(
            timerInterval: range,
            countsDown: true,
            showsHours: timer.totalSeconds >= 3600
        )
        .monospacedDigit()
    }
}

// MARK: - Small widget

struct SmallPetWidgetView: View {
    let snapshot: PetSnapshot

    var body: some View {
        VStack(spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(snapshot.petName)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if snapshot.streakDays > 0 {
                    HStack(spacing: 2) {
                        Image(systemName: "flame.fill")
                        Text("\(snapshot.streakDays)")
                    }
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(AppTheme.accent)
                }
            }

            PixelCatView(frame: timerFrame(snapshot))
                .frame(width: 70, height: 70)

            if let timer = snapshot.timer {
                countdownText(timer, snapshot: snapshot)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            } else {
                Text(snapshot.line)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Button(intent: PetCatIntent()) {
                Label("Погладить", systemImage: "hand.tap.fill")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                    .background(AppTheme.card.opacity(0.85), in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Medium widget

struct MediumPetWidgetView: View {
    let snapshot: PetSnapshot

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.65))
                PixelCatView(frame: timerFrame(snapshot))
                    .frame(width: 90, height: 90)
            }
            .frame(width: 100, height: 100)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 4) {
                    Text(snapshot.petName)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.ink)
                        .lineLimit(1)
                    Text(snapshot.moodEmoji)
                        .font(.caption)
                    Spacer(minLength: 0)
                    if snapshot.streakDays > 0 {
                        HStack(spacing: 2) {
                            Image(systemName: "flame.fill")
                            Text("\(snapshot.streakDays)")
                        }
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AppTheme.accent)
                    }
                }

                if let timer = snapshot.timer {
                    HStack(spacing: 5) {
                        Text(timer.title)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.ink)
                        countdownText(timer, snapshot: snapshot)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.accent)
                    }
                    if let task = timer.taskTitle, !task.isEmpty {
                        Text(task)
                            .font(.caption2)
                            .foregroundStyle(AppTheme.muted)
                            .lineLimit(1)
                    } else {
                        Text(snapshot.line)
                            .font(.caption2)
                            .foregroundStyle(AppTheme.muted)
                            .lineLimit(1)
                    }
                } else {
                    Text(snapshot.line)
                        .font(.caption)
                        .foregroundStyle(AppTheme.muted)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Сегодня \(PetFormat.hoursMinutes(snapshot.focusMinutesToday)) · 🍅 \(snapshot.pomodorosToday)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(AppTheme.ink.opacity(0.75))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                Spacer(minLength: 2)

                HStack(spacing: 6) {
                    if snapshot.timer == nil {
                        widgetButton(title: "Погладить", icon: "hand.tap.fill", intent: PetCatIntent())
                        widgetButton(title: "Покормить", icon: "fork.knife", intent: FeedPetIntent())
                        widgetButton(title: "Фокус", icon: "play.fill", intent: StartFocusIntent())
                    } else {
                        widgetButton(title: "Погладить", icon: "hand.tap.fill", intent: PetCatIntent())
                        widgetButton(title: "Покормить", icon: "fork.knife", intent: FeedPetIntent())
                        widgetButton(title: "Стоп", icon: "stop.fill", intent: StopFocusIntent())
                    }
                }
            }
        }
    }

    private func widgetButton<I: AppIntent>(title: String, icon: String, intent: I) -> some View {
        Button(intent: intent) {
            HStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 9, weight: .semibold))
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(AppTheme.ink)
            .padding(.horizontal, 6)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(AppTheme.card.opacity(0.9), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Lock Screen widgets

struct AccessoryCircularPetView: View {
    let snapshot: PetSnapshot

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            PixelCatView(frame: timerFrame(snapshot), showsSleepZ: false)
                .frame(width: 38, height: 38)
        }
        .widgetLabel {
            Text(snapshot.petName)
        }
    }
}

struct AccessoryRectangularPetView: View {
    let snapshot: PetSnapshot

    var body: some View {
        HStack(spacing: 8) {
            PixelCatView(frame: timerFrame(snapshot), showsSleepZ: false)
                .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 1) {
                Text(snapshot.petName)
                    .font(.headline)
                    .widgetAccentable()
                if let timer = snapshot.timer {
                    countdownText(timer, snapshot: snapshot)
                        .font(.caption.weight(.bold))
                } else {
                    Text(snapshot.line)
                        .font(.caption)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
        }
    }
}
