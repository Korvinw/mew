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
        .description("Котик живёт в своей сцене: гуляет, отдыхает, встречает Новый год и работает с вами.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
        .contentMarginsDisabled()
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
            switch family {
            case .systemSmall:
                SceneBackdrop(scene: entry.snapshot.scene)
            case .systemMedium:
                WidgetCardBackdrop(scene: entry.snapshot.scene)
            default:
                Color.clear
            }
        }
    }
}

// MARK: - Backdrops

struct SceneBackdrop: View {
    let scene: PetScene

    var body: some View {
        ZStack {
            scene.accent.opacity(0.35)
            if CatArt.has(scene.assetName) {
                Image(scene.assetName)
                    .resizable()
                    .scaledToFill()
            }
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.42), location: 0.0),
                    .init(color: .black.opacity(0.04), location: 0.36),
                    .init(color: .black.opacity(0.30), location: 0.64),
                    .init(color: .black.opacity(0.88), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}

struct WidgetCardBackdrop: View {
    let scene: PetScene

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "1B1C23"), Color(hex: "0E0F13")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [scene.accent.opacity(0.24), Color.clear],
                center: .topTrailing,
                startRadius: 2,
                endRadius: 250
            )
        }
    }
}

// MARK: - Small widget

struct SmallPetWidgetView: View {
    let snapshot: PetSnapshot

    private var accent: Color { snapshot.scene.accent }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 4) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(snapshot.petName)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .shadow(color: .black.opacity(0.35), radius: 4, y: 1)
                    ActivityChip(title: snapshot.activityTitle, accent: accent, onImage: true)
                }
                Spacer(minLength: 0)
                if snapshot.streakDays > 0 {
                    StreakPill(days: snapshot.streakDays, accent: accent, onImage: true)
                }
            }
            Spacer(minLength: 0)
            CatArtView(pose: CatArt.pose(rawFrame: snapshot.frame), look: snapshot.look)
                .frame(height: 82)
                .frame(maxWidth: .infinity)
                .shadow(color: .black.opacity(0.35), radius: 6, y: 4)
            Spacer(minLength: 0)
            if let timer = snapshot.timer {
                TimerPill(timer: timer, snapshot: snapshot)
            } else {
                Button(intent: PetCatIntent()) {
                    HStack(spacing: 4) {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text("Погладить")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(Color(hex: "17130F"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 26)
                    .background(accent, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Погладить")
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 11)
        .padding(.bottom, 11)
    }
}

// MARK: - Medium widget

struct MediumPetWidgetView: View {
    let snapshot: PetSnapshot

    private var accent: Color { snapshot.scene.accent }

    var body: some View {
        HStack(spacing: 11) {
            stage
            info
        }
        .padding(10)
    }

    private var stage: some View {
        ZStack {
            if CatArt.has(snapshot.scene.assetName) {
                Image(snapshot.scene.assetName)
                    .resizable()
                    .scaledToFill()
            } else {
                snapshot.scene.accent.opacity(0.4)
            }
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.30), location: 0.0),
                    .init(color: .black.opacity(0.0), location: 0.42),
                    .init(color: .black.opacity(0.42), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            VStack {
                HStack {
                    ActivityChip(title: snapshot.activityTitle, accent: accent, onImage: true)
                    Spacer(minLength: 0)
                }
                Spacer(minLength: 0)
            }
            .padding(7)
            VStack {
                Spacer(minLength: 0)
                CatArtView(pose: CatArt.pose(rawFrame: snapshot.frame), look: snapshot.look)
                    .frame(height: 106)
                    .frame(maxWidth: .infinity)
                    .shadow(color: .black.opacity(0.35), radius: 7, y: 4)
            }
            .padding(.bottom, 3)
        }
        .frame(width: 136, height: 150)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 6) {
                Text(snapshot.petName)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(snapshot.look.gender.noun)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white.opacity(0.42))
                    .lineLimit(1)
                Spacer(minLength: 0)
                if snapshot.streakDays > 0 {
                    StreakPill(days: snapshot.streakDays, accent: accent, onImage: false)
                }
            }
            Text(snapshot.line)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(.white.opacity(0.66))
                .lineLimit(1)
                .padding(.top, 3)
            Spacer(minLength: 4)
            if let timer = snapshot.timer {
                FocusBlock(timer: timer, snapshot: snapshot, accent: accent)
            } else {
                TodayBlock(snapshot: snapshot, accent: accent)
            }
            Spacer(minLength: 6)
            HStack(spacing: 6) {
                RoundIconButton(intent: PetCatIntent(), icon: "hand.tap.fill", label: "Погладить")
                RoundIconButton(intent: FeedPetIntent(), icon: "fork.knife", label: "Покормить")
                if snapshot.timer == nil {
                    PrimaryPill(title: "Фокус", icon: "play.fill", accent: accent, intent: StartFocusIntent())
                } else {
                    PrimaryPill(title: "Стоп", icon: "stop.fill", accent: Color(hex: "FF7A7A"), intent: StopFocusIntent())
                }
            }
        }
    }
}

// MARK: - Blocks

struct TodayBlock: View {
    let snapshot: PetSnapshot
    let accent: Color

    private var progress: Double {
        guard snapshot.goalMinutes > 0 else { return 0 }
        return min(1, max(0, Double(snapshot.focusMinutesToday) / Double(snapshot.goalMinutes)))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("СЕГОДНЯ")
                    .font(.system(size: 9, weight: .heavy))
                    .tracking(1.1)
                    .foregroundStyle(.white.opacity(0.42))
                Spacer(minLength: 0)
                IconStat(icon: "timer", value: "\(snapshot.pomodorosToday)")
                IconStat(icon: "checkmark.circle.fill", value: "\(snapshot.tasksDoneToday)")
            }
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text("\(snapshot.focusMinutesToday)")
                    .font(.system(size: 25, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                Text("/ \(snapshot.goalMinutes) мин")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.45))
            }
            GlowBar(value: progress, tint: accent)
        }
    }
}

struct FocusBlock: View {
    let timer: PetSnapshot.SnapshotTimer
    let snapshot: PetSnapshot
    let accent: Color

    private var progress: Double {
        guard timer.totalSeconds > 0 else { return 0 }
        if timer.isPaused {
            return min(1, max(0, 1 - (timer.pausedRemaining ?? 0) / timer.totalSeconds))
        }
        let remaining = max(0, timer.endsAt.timeIntervalSince(snapshot.updatedAt))
        return min(1, max(0, 1 - remaining / timer.totalSeconds))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(timer.isPaused ? "ПАУЗА" : timer.title.uppercased())
                    .font(.system(size: 9, weight: .heavy))
                    .tracking(1.1)
                    .foregroundStyle(accent)
                Spacer(minLength: 0)
                if let task = timer.taskTitle, !task.isEmpty {
                    Text(task)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.white.opacity(0.5))
                        .lineLimit(1)
                }
            }
            TimerDigits(timer: timer, snapshot: snapshot)
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(accent)
            GlowBar(value: progress, tint: accent)
        }
    }
}

// MARK: - Small parts

struct TimerDigits: View {
    let timer: PetSnapshot.SnapshotTimer
    let snapshot: PetSnapshot

    var body: some View {
        if timer.isPaused {
            Text(PetFormat.clock(timer.pausedRemaining ?? 0))
        } else if let range = snapshot.timerRange {
            Text(timerInterval: range, countsDown: true, showsHours: timer.totalSeconds >= 3600)
        } else {
            Text(PetFormat.clock(0))
        }
    }
}

struct TimerPill: View {
    let timer: PetSnapshot.SnapshotTimer
    let snapshot: PetSnapshot

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(snapshot.scene.accent)
                .frame(width: 6, height: 6)
            Text(timer.isPaused ? "Пауза" : timer.title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white.opacity(0.78))
            Spacer(minLength: 0)
            TimerDigits(timer: timer, snapshot: snapshot)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundStyle(snapshot.scene.accent)
        }
        .padding(.horizontal, 10)
        .frame(height: 26)
        .frame(maxWidth: .infinity)
        .background(Color.black.opacity(0.38), in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.10), lineWidth: 1))
    }
}

struct GlowBar: View {
    let value: Double
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.12))
                Capsule()
                    .fill(tint)
                    .frame(width: max(6, geo.size.width * CGFloat(min(1, max(0, value)))))
                    .shadow(color: tint.opacity(0.7), radius: 4)
            }
        }
        .frame(height: 6)
    }
}

struct ActivityChip: View {
    let title: String
    let accent: Color
    var onImage: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(accent)
                .frame(width: 5, height: 5)
            Text(title)
                .font(.system(size: 9.5, weight: .semibold))
                .foregroundStyle(.white.opacity(0.92))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .background(Color.black.opacity(onImage ? 0.36 : 0.30), in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.10), lineWidth: 0.8))
    }
}

struct StreakPill: View {
    let days: Int
    let accent: Color
    var onImage: Bool = false

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "flame.fill")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(accent)
            Text("\(days)")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .background(Color.black.opacity(onImage ? 0.38 : 0.28), in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.10), lineWidth: 0.8))
    }
}

struct IconStat: View {
    let icon: String
    let value: String

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .bold))
            Text(value)
                .font(.system(size: 10, weight: .semibold))
                .monospacedDigit()
        }
        .foregroundStyle(.white.opacity(0.55))
    }
}

struct RoundIconButton<I: AppIntent>: View {
    let intent: I
    let icon: String
    let label: String

    var body: some View {
        Button(intent: intent) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white.opacity(0.92))
                .frame(width: 28, height: 28)
                .background(Color.white.opacity(0.10), in: Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.08), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

struct PrimaryPill<I: AppIntent>: View {
    let title: String
    let icon: String
    let accent: Color
    let intent: I

    var body: some View {
        Button(intent: intent) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 9, weight: .heavy))
                Text(title)
                    .font(.system(size: 11, weight: .bold))
                    .lineLimit(1)
            }
            .foregroundStyle(Color(hex: "17130F"))
            .frame(maxWidth: .infinity)
            .frame(height: 28)
            .background(accent, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

// MARK: - Lock Screen widgets

struct AccessoryCircularPetView: View {
    let snapshot: PetSnapshot

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            CatArtView(pose: CatArt.pose(rawFrame: snapshot.frame), look: snapshot.look)
                .frame(width: 40, height: 40)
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
            CatArtView(pose: CatArt.pose(rawFrame: snapshot.frame), look: snapshot.look)
                .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 1) {
                Text(snapshot.petName)
                    .font(.headline)
                    .widgetAccentable()
                if let timer = snapshot.timer {
                    TimerDigits(timer: timer, snapshot: snapshot)
                        .font(.caption.weight(.bold))
                        .monospacedDigit()
                } else {
                    Text(snapshot.activityTitle)
                        .font(.caption.weight(.semibold))
                        .lineLimit(1)
                }
                Text(snapshot.line)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
    }
}
