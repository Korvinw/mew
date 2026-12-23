import SwiftUI
import PetCore
import PetShared

struct ProgressScreen: View {
    @Environment(PetEngine.self) private var engine

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                ScreenTitle(title: "Прогресс")
                todayCard
                weekCard
                totalsCard
                achievementsCard
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 120)
        }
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
                        .foregroundStyle(Mew.muted)
                    Text(PetFormat.hoursMinutes(engine.todayFocusMinutes))
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundStyle(Mew.ink)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(Mew.orangeSoft, lineWidth: 9)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Mew.orange, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(progress * 100))%")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Mew.ink)
                }
                .frame(width: 64, height: 64)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Mew.line)
                    Capsule()
                        .fill(Mew.orangeGradient)
                        .frame(width: max(8, geo.size.width * CGFloat(progress)))
                }
            }
            .frame(height: 8)

            HStack(spacing: 8) {
                statBadge(icon: "timer", title: "Помодоро", value: "\(engine.todayPomodoros)")
                statBadge(icon: "checkmark.circle.fill", title: "Задач", value: "\(engine.todayTasksDone)")
                statBadge(icon: "flame.fill", title: "Серия", value: "\(engine.streakDays) дн.")
            }

            Text("Цель на день: \(PetFormat.hoursMinutes(engine.state.goalMinutes)). День идёт в серию, если фокус ≥ \(Stats.streakThresholdMinutes) мин.")
                .font(.caption2)
                .foregroundStyle(Mew.muted)
        }
        .mewCard(padding: 16)
    }

    private func statBadge(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(Mew.orange)
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Mew.ink)
            Text(title)
                .font(.caption2)
                .foregroundStyle(Mew.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Mew.bg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var weekCard: some View {
        let bars = Stats.week(state: engine.state, now: engine.now)
        let maxMinutes = max(30, bars.map(\.minutes).max() ?? 0)
        return VStack(alignment: .leading, spacing: 12) {
            Text("Последние 7 дней")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Mew.ink)
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(bars) { bar in
                    VStack(spacing: 4) {
                        Text(bar.minutes > 0 ? "\(bar.minutes)" : " ")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(Mew.muted)
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(bar.isToday ? AnyShapeStyle(Mew.orangeGradient) : AnyShapeStyle(Mew.orangeSoft))
                            .frame(height: max(6, CGFloat(bar.minutes) / CGFloat(maxMinutes) * 84))
                        Text(bar.weekday)
                            .font(.system(size: 10, weight: bar.isToday ? .bold : .regular))
                            .foregroundStyle(bar.isToday ? Mew.ink : Mew.muted)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 124, alignment: .bottom)
        }
        .mewCard(padding: 16)
    }

    private var totalsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Всего")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Mew.ink)
            totalRow(icon: "hand.tap.fill", title: "Погладили", value: "\(engine.state.totalPets)")
            totalRow(icon: "fork.knife", title: "Покормили", value: "\(engine.state.totalFeeds)")
            totalRow(icon: "tennisball.fill", title: "Поиграли", value: "\(engine.state.totalPlays)")
        }
        .mewCard(padding: 16)
    }

    private func totalRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 10) {
            ZStack {
                Circle().fill(Mew.orangeSoft).frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Mew.orange)
            }
            Text(title)
                .font(.subheadline)
                .foregroundStyle(Mew.ink)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Mew.ink)
        }
    }

    private var achievementsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Достижения")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Mew.ink)
            let badges: [(id: String, title: String, done: Bool)] = [
                ("Первый фокус", "timer", engine.todayPomodoros > 0 || engine.state.days.values.contains { $0.pomodoros > 0 }),
                ("Серия 3 дня", "flame.fill", engine.streakDays >= 3),
                ("Серия 7 дней", "flame.fill", engine.streakDays >= 7),
                ("10 помодоро", "star.fill", engine.state.days.values.reduce(0) { $0 + $1.pomodoros } >= 10)
            ]
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(badges, id: \.id) { badge in
                    HStack(spacing: 8) {
                        Image(systemName: badge.done ? "checkmark.seal.fill" : "lock.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(badge.done ? Mew.orange : Mew.muted.opacity(0.7))
                        Text(badge.title)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(badge.done ? Mew.ink : Mew.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 10)
                    .background(badge.done ? Mew.orangeSoft.opacity(0.8) : Mew.bg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
        .mewCard(padding: 16)
    }
}
