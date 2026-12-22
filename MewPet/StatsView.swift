import SwiftUI
import PetCore
import PetShared

struct StatsView: View {
    @Environment(PetEngine.self) private var engine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    todayCard
                    weekCard
                    totalsCard
                }
                .padding(16)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Статистика")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") {
                        dismiss()
                    }
                    .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .preferredColorScheme(.light)
    }

    private var progress: Double {
        let goal = max(1, engine.state.goalMinutes)
        return min(1, Double(engine.todayFocusMinutes) / Double(goal))
    }

    private var todayCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Сегодня")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.muted)
                    Text(PetFormat.hoursMinutes(engine.todayFocusMinutes))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(AppTheme.accentSoft, lineWidth: 9)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(AppTheme.accent, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(progress * 100))%")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.ink)
                }
                .frame(width: 64, height: 64)
            }

            ProgressView(value: progress, total: 1)
                .tint(AppTheme.accent)

            HStack(spacing: 8) {
                statBadge(icon: "timer", title: "Помодоро", value: "\(engine.todayPomodoros)")
                statBadge(icon: "checkmark.circle.fill", title: "Задач", value: "\(engine.todayTasksDone)")
                statBadge(icon: "flame.fill", title: "Серия", value: "\(engine.streakDays) дн.")
            }

            Text("Цель на день: \(PetFormat.hoursMinutes(engine.state.goalMinutes)). День идёт в серию, если фокус ≥ \(Stats.streakThresholdMinutes) мин.")
                .font(.caption2)
                .foregroundStyle(AppTheme.muted)
        }
        .padding(16)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func statBadge(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(AppTheme.accent)
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AppTheme.ink)
            Text(title)
                .font(.caption2)
                .foregroundStyle(AppTheme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(AppTheme.background, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var weekCard: some View {
        let bars = Stats.week(state: engine.state, now: engine.now)
        let maxMinutes = max(30, bars.map(\.minutes).max() ?? 0)
        return VStack(alignment: .leading, spacing: 12) {
            Text("Последние 7 дней")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.muted)
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(bars) { bar in
                    VStack(spacing: 4) {
                        Text(bar.minutes > 0 ? "\(bar.minutes)" : " ")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(AppTheme.muted)
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(bar.isToday ? AppTheme.accent : AppTheme.accentSoft)
                            .frame(height: max(6, CGFloat(bar.minutes) / CGFloat(maxMinutes) * 84))
                        Text(bar.weekday)
                            .font(.system(size: 10, weight: bar.isToday ? .bold : .regular))
                            .foregroundStyle(bar.isToday ? AppTheme.ink : AppTheme.muted)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 124, alignment: .bottom)
        }
        .padding(16)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var totalsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Всего")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.muted)
            totalRow(icon: "hand.tap.fill", title: "Погладили", value: "\(engine.state.totalPets)")
            totalRow(icon: "fork.knife", title: "Покормили", value: "\(engine.state.totalFeeds)")
            totalRow(icon: "tennisball.fill", title: "Поиграли", value: "\(engine.state.totalPlays)")
        }
        .padding(16)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func totalRow(icon: String, title: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(AppTheme.accent)
                .frame(width: 22)
            Text(title)
                .font(.subheadline)
                .foregroundStyle(AppTheme.ink)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.ink)
        }
    }
}
