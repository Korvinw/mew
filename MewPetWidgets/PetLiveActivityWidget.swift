import SwiftUI
import WidgetKit
import ActivityKit
import PetCore
import PetShared

struct PetLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PetActivityAttributes.self) { context in
            PetLockScreenLiveView(context: context)
                .activityBackgroundTint(Color(hex: "FFF3E0"))
                .activitySystemActionForegroundColor(AppTheme.ink)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    CatArtView(frame: frame(from: context), look: context.state.look)
                        .frame(width: 46, height: 46)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    timerText(context: context)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Color(hex: "FFB45C"))
                        .padding(.trailing, 6)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 2) {
                        Text(headerText(context: context))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(context.state.line)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.7))
                            .lineLimit(1)
                    }
                }
            } compactLeading: {
                CatArtView(frame: frame(from: context), look: context.state.look)
                    .frame(width: 24, height: 24)
            } compactTrailing: {
                compactTimer(context: context)
            } minimal: {
                CatArtView(frame: frame(from: context), look: context.state.look)
                    .frame(width: 24, height: 24)
            }
            .keylineTint(AppTheme.accent)
        }
    }

    private func frame(from context: ActivityViewContext<PetActivityAttributes>) -> CatFrame {
        CatFrame(rawValue: context.state.frame) ?? .sit
    }

    @ViewBuilder
    private func timerText(context: ActivityViewContext<PetActivityAttributes>) -> some View {
        if context.state.isPaused {
            Text(PetFormat.clock(context.state.pausedRemaining ?? 0))
        } else {
            Text(
                timerInterval: context.state.timerRange,
                countsDown: true,
                showsHours: context.state.totalSeconds >= 3600
            )
        }
    }

    @ViewBuilder
    private func compactTimer(context: ActivityViewContext<PetActivityAttributes>) -> some View {
        if context.state.isPaused {
            Text(PetFormat.clock(context.state.pausedRemaining ?? 0))
                .font(.caption2.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.white)
        } else {
            Text(
                timerInterval: context.state.timerRange,
                countsDown: true,
                showsHours: false
            )
            .font(.caption2.weight(.semibold))
            .monospacedDigit()
            .foregroundStyle(.white)
            .frame(maxWidth: 52)
        }
    }

    private func headerText(context: ActivityViewContext<PetActivityAttributes>) -> String {
        if let task = context.state.taskTitle, !task.isEmpty {
            return "\(context.state.timerTitle) · \(task)"
        }
        return "\(context.state.timerTitle) · \(context.attributes.petName)"
    }
}

struct PetLockScreenLiveView: View {
    let context: ActivityViewContext<PetActivityAttributes>

    var body: some View {
        HStack(spacing: 12) {
            CatArtView(frame: CatFrame(rawValue: context.state.frame) ?? .sit, look: context.state.look)
                .frame(width: 52, height: 52)
            VStack(alignment: .leading, spacing: 2) {
                Text(headerText)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)
                Text(context.state.line)
                    .font(.caption)
                    .foregroundStyle(AppTheme.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: 6)
            VStack(alignment: .trailing, spacing: 8) {
                timerView
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(AppTheme.accent)
                HStack(spacing: 8) {
                    Button(intent: TogglePauseLiveIntent()) {
                        Image(systemName: context.state.isPaused ? "play.fill" : "pause.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(AppTheme.ink)
                            .frame(width: 30, height: 30)
                            .background(AppTheme.accentSoft, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(context.state.isPaused ? "Продолжить" : "Пауза")

                    Button(intent: StopTimerLiveIntent()) {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color(hex: "C0453E"))
                            .frame(width: 30, height: 30)
                            .background(Color(hex: "FBE3E3"), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Завершить")
                }
            }
        }
        .padding(16)
    }

    private var headerText: String {
        if let task = context.state.taskTitle, !task.isEmpty {
            return "\(context.state.timerTitle) · \(task)"
        }
        return "\(context.state.timerTitle) · \(context.attributes.petName)"
    }

    @ViewBuilder
    private var timerView: some View {
        if context.state.isPaused {
            Text(PetFormat.clock(context.state.pausedRemaining ?? 0))
        } else {
            Text(
                timerInterval: context.state.timerRange,
                countsDown: true,
                showsHours: context.state.totalSeconds >= 3600
            )
        }
    }
}
