import SwiftUI

struct TodayView: View {
    @Environment(LogStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(AppRouter.self) private var router

    var body: some View {
        let today = router.today
        let yesterday = today.adding(days: -1)
        ScrollView {
            VStack(spacing: 16) {
                header(today)
                // Two columns on a wide screen (iPhone Duo open, Pro Max in landscape).
                // Phones keep the original order: today, yesterday, streak, last 7 days, goals.
                AdaptiveColumns {
                    TodayCard(day: today)
                    if store.entry(yesterday) == nil {
                        YesterdayCard(day: yesterday)
                    }
                } secondary: {
                    StreakCard(today: today)
                    RecentDaysCard(today: today)
                    if settings.weeklyLimit > 0 || settings.dryDaysGoal > 0 {
                        GoalsCard(today: today)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
            .contentColumn()
        }
        .background(Theme.background)
    }

    private func header(_ today: DayKey) -> some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                // Long weekday names (Malayalam, Greek, Finnish…) shrink rather than wrap on a 375-point iPhone SE.
                Text(verbatim: Fmt.weekdayName(today))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(verbatim: Fmt.fullDate(today))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .layoutPriority(1)
            Spacer(minLength: 8)
            Wordmark(size: 17)
                .padding(.bottom, 6)
        }
        .padding(.top, 12)
        .padding(.horizontal, 4)
    }
}

/// Today's entry, or the one-tap choice when today is still open.
private struct TodayCard: View {
    let day: DayKey
    @Environment(LogStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(AppRouter.self) private var router

    var body: some View {
        let entry = store.entry(day)
        VStack(alignment: .leading, spacing: 16) {
            if let entry {
                HStack(spacing: 14) {
                    DayDot(day: day, entry: entry, palette: settings.palette, scale: settings.scale, numberSize: 22)
                        .frame(width: 62)
                    VStack(alignment: .leading, spacing: 3) {
                        if entry.isDry {
                            Text("Dry day logged").font(.title3.bold())
                            Text("Nice. Your streak thanks you.").font(.subheadline).foregroundStyle(.secondary)
                        } else {
                            Text("\(entry.total) drinks").font(.title3.bold())
                            if settings.trackDrinkTypes {
                                Text(verbatim: entry.breakdown).font(.subheadline).foregroundStyle(.secondary)
                            } else {
                                Text(settings.scale.level(entry.total).name).font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                    }
                    Spacer(minLength: 0)
                    Button("Edit") { router.editingDay = day }
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.capsule)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text("How was today?").font(.title2.bold())
                    Text("One tap is all it takes.").font(.subheadline).foregroundStyle(.secondary)
                }
                HStack(spacing: 10) {
                    Button {
                        store.markDry(day)
                    } label: {
                        Label("Dry day", systemImage: "drop.fill")
                    }
                    .buttonStyle(PillButtonStyle(background: settings.palette.fill(.dry), foreground: settings.palette.onFill(.dry)))

                    Button {
                        router.editingDay = day
                    } label: {
                        Label("I had drinks", systemImage: "plus")
                    }
                    .buttonStyle(PillButtonStyle(background: Color.primary.opacity(0.08), foreground: .primary))
                }
                .fixedSize(horizontal: false, vertical: true)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("Quick tally")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                if settings.trackDrinkTypes {
                    HStack(spacing: 8) {
                        ForEach(DrinkType.allCases) { type in
                            Button {
                                store.addDrink(type, on: day)
                            } label: {
                                VStack(spacing: 2) {
                                    Text(verbatim: type.emoji).font(.title2)
                                    Text(verbatim: "+1").font(.caption2.weight(.bold)).foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(Text("Add one: \(Text(type.name))"))
                        }
                    }
                } else {
                    Button {
                        var entry = store.entry(day) ?? DayEntry()
                        entry.setTotal(entry.total + 1)
                        store.set(entry, for: day)
                    } label: {
                        Label("Add a drink", systemImage: "plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .card()
        .sensoryFeedback(.impact(weight: .light), trigger: entry)
        .animation(.snappy, value: entry)
    }
}

/// A nudge for people who log the next morning.
private struct YesterdayCard: View {
    let day: DayKey
    @Environment(LogStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(AppRouter.self) private var router

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Yesterday is still open").font(.subheadline.weight(.semibold))
                Text(verbatim: Fmt.longDay(day)).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Button {
                store.markDry(day)
            } label: {
                Image(systemName: "drop.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(settings.palette.onFill(.dry))
                    .frame(width: 40, height: 40)
                    .background(settings.palette.fill(.dry), in: Circle())
            }
            .accessibilityLabel(Text("Log a dry day"))
            Button {
                router.editingDay = day
            } label: {
                Image(systemName: "plus")
                    .font(.subheadline.weight(.bold))
                    .frame(width: 40, height: 40)
                    .background(Color.primary.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Log drinks…"))
        }
        .card(padding: 14)
    }
}

private struct StreakCard: View {
    let today: DayKey
    @Environment(LogStore.self) private var store
    @Environment(AppSettings.self) private var settings

    var body: some View {
        let streak = Insights.streaks(store.entries, today: today)
        let next = Insights.nextMilestone(after: streak.current)
        let progress = Double(streak.current) / Double(next)
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Dry streak")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text("\(streak.current) days")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .contentTransition(.numericText())
                Text("Best: \(Text("\(streak.best) days"))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            ZStack {
                Circle().stroke(Color.primary.opacity(0.08), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(settings.palette.fill(.dry), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 0) {
                    Text("Next").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                    Text(next, format: .number).font(.system(.title3, design: .rounded).weight(.bold))
                }
            }
            .frame(width: 82, height: 82)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Next milestone: \(Text("\(next) days"))"))
        }
        .card()
        .animation(.snappy, value: streak.current)
    }
}

private struct RecentDaysCard: View {
    let today: DayKey
    @Environment(LogStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(AppRouter.self) private var router

    var body: some View {
        let days = (0..<7).map { today.adding(days: $0 - 6) }
        let dry = days.filter { store.entry($0)?.isDry == true }.count
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Last 7 days").font(.headline)
                Spacer()
                Text("\(dry)/7 dry").font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
            }
            HStack(spacing: 8) {
                ForEach(days) { day in
                    VStack(spacing: 6) {
                        Text(verbatim: Fmt.shortWeekday(day.weekday))
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(day == today ? .primary : .secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Button {
                            router.editingDay = day
                        } label: {
                            DayDot(day: day, entry: store.entry(day), palette: settings.palette, scale: settings.scale, isToday: day == today, numberSize: 14)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(store.entry(day).accessibilitySummary(day))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .card()
    }
}

private struct GoalsCard: View {
    let today: DayKey
    @Environment(LogStore.self) private var store
    @Environment(AppSettings.self) private var settings

    var body: some View {
        let start = today.startOfWeek(firstWeekday: settings.firstWeekday)
        let stats = Insights.period(store.entries, from: start, to: today, scale: settings.scale)
        VStack(alignment: .leading, spacing: 14) {
            Text("This week").font(.headline)
            if settings.weeklyLimit > 0 {
                goalRow(
                    title: "Drinks",
                    value: stats.total,
                    target: settings.weeklyLimit,
                    color: stats.total > settings.weeklyLimit ? settings.palette.fill(.heavy) : settings.palette.fill(.light),
                    caption: stats.total > settings.weeklyLimit
                        ? String(localized: "Over your weekly limit")
                        : String(localized: "\(settings.weeklyLimit - stats.total) left before your limit")
                )
            }
            if settings.dryDaysGoal > 0 {
                goalRow(
                    title: "Dry days",
                    value: stats.dry,
                    target: settings.dryDaysGoal,
                    color: settings.palette.fill(.dry),
                    caption: stats.dry >= settings.dryDaysGoal
                        ? String(localized: "Goal reached. Well done!")
                        : String(localized: "\(settings.dryDaysGoal - stats.dry) to go")
                )
            }
        }
        .card()
    }

    private func goalRow(title: LocalizedStringKey, value: Int, target: Int, color: Color, caption: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title).font(.subheadline.weight(.semibold))
                Spacer()
                Text(verbatim: "\(value.formatted()) / \(target.formatted())")
                    .font(.subheadline.weight(.bold))
                    .monospacedDigit()
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.08))
                    Capsule().fill(color)
                        .frame(width: proxy.size.width * min(1, Double(value) / Double(max(target, 1))))
                }
            }
            .frame(height: 10)
            Text(verbatim: caption).font(.caption).foregroundStyle(.secondary)
        }
    }
}
