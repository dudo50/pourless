import Charts
import SwiftUI

enum InsightRange: String, CaseIterable, Identifiable {
    case week, month, year, all

    var id: String { rawValue }

    var label: LocalizedStringResource {
        switch self {
        case .week: "7 days"
        case .month: "30 days"
        case .year: "12 months"
        case .all: "All time"
        }
    }
}

struct InsightsView: View {
    @Environment(LogStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(AppRouter.self) private var router

    @State private var range: InsightRange = .month

    var body: some View {
        let today = router.today
        let start = startDay(today)
        let stats = Insights.period(store.entries, from: start, to: today, scale: settings.scale)
        let streak = Insights.streaks(store.entries, today: today)

        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("Range", selection: $range) {
                        ForEach(InsightRange.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    if stats.logged == 0 {
                        ContentUnavailableView {
                            Label("Nothing to show yet", systemImage: "chart.bar.xaxis")
                        } description: {
                            Text("Log a few days and your patterns will appear here.")
                        }
                        .padding(.top, 40)
                    } else {
                        AdaptiveColumns {
                            tiles(stats, streak: streak)
                            dayMixCard(stats)
                            if stats.total > 0 {
                                typeCard(stats)
                            }
                        } secondary: {
                            trendCard(start: start, today: today)
                            weekdayCard(stats)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
                .contentColumn()
            }
            .background(Theme.background)
            .navigationTitle("Insights")
        }
    }

    private func startDay(_ today: DayKey) -> DayKey {
        switch range {
        case .week: return today.adding(days: -6)
        case .month: return today.adding(days: -29)
        case .year: return today.adding(days: -364)
        case .all: return min(store.firstDay ?? today, today)
        }
    }

    // MARK: Tiles

    private func tiles(_ stats: PeriodStats, streak: (current: Int, best: Int)) -> some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 10) {
            GridRow {
                StatTile(
                    title: "Dry days",
                    value: stats.dry.formatted(),
                    detail: String(localized: "\(Fmt.percent(stats.dryRate)) of logged days"),
                    color: settings.palette.fill(.dry)
                )
                StatTile(
                    title: "Drinks",
                    value: stats.total.formatted(),
                    detail: String(localized: "\(Fmt.decimal(stats.perWeek)) per week")
                )
            }
            GridRow {
                StatTile(
                    title: "On drinking days",
                    value: Fmt.decimal(stats.perDrinkingDay),
                    detail: String(localized: "drinks on average")
                )
                StatTile(
                    title: "Logged",
                    value: "\(stats.logged.formatted())/\(stats.dayCount.formatted())",
                    detail: String(localized: "days with an entry")
                )
            }
            GridRow {
                StatTile(
                    title: "Dry streak",
                    value: streak.current.formatted(),
                    detail: String(localized: "Best: \(streak.best)")
                )
                StatTile(
                    title: "Biggest day",
                    value: (stats.heaviest?.drinks ?? 0).formatted(),
                    detail: stats.heaviest.map { Fmt.shortDay($0.day) } ?? "—"
                )
            }
        }
    }

    // MARK: Trend

    private struct DayPoint: Identifiable {
        let day: DayKey
        let drinks: Int
        let level: Level
        var id: Int { day.id }
        var date: Date { day.date() }
    }

    @ViewBuilder
    private func trendCard(start: DayKey, today: DayKey) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Drinks over time").font(.headline)
            if range == .week || range == .month {
                let points = dailyPoints(start: start, today: today)
                Chart(points) { point in
                    if point.drinks == 0 {
                        PointMark(x: .value("Day", point.date, unit: .day), y: .value("Drinks", 0))
                            .foregroundStyle(settings.palette.fill(.dry))
                            .symbolSize(40)
                    } else {
                        BarMark(x: .value("Day", point.date, unit: .day), y: .value("Drinks", point.drinks))
                            .foregroundStyle(settings.palette.fill(point.level))
                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    }
                }
                .chartXScale(domain: start.date().addingTimeInterval(-43_200)...today.date().addingTimeInterval(43_200))
                .chartXAxis {
                    if range == .week {
                        AxisMarks(values: .stride(by: .day)) { _ in
                            AxisValueLabel(format: Fmt.date.weekday(.narrow), centered: true)
                        }
                    } else {
                        AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                            AxisGridLine()
                            AxisValueLabel(format: Fmt.date.day().month(.abbreviated))
                        }
                    }
                }
                .frame(height: 180)
            } else {
                let months = Insights.monthTotals(store.entries, from: start, to: today)
                Chart(months) { item in
                    BarMark(x: .value("Month", item.month.first.date(), unit: .month), y: .value("Drinks", item.drinks))
                        .foregroundStyle(Theme.accent.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .month, count: months.count > 14 ? 3 : 1)) { _ in
                        AxisValueLabel(format: Fmt.date.month(.narrow), centered: true)
                    }
                }
                .frame(height: 180)
            }
        }
        .card()
    }

    private func dailyPoints(start: DayKey, today: DayKey) -> [DayPoint] {
        var points: [DayPoint] = []
        var day = start
        while day <= today {
            if let entry = store.entry(day) {
                points.append(DayPoint(day: day, drinks: entry.total, level: settings.scale.level(entry.total)))
            }
            day = day.adding(days: 1)
        }
        return points
    }

    // MARK: Day mix

    private func dayMixCard(_ stats: PeriodStats) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Kinds of days").font(.headline)
            GeometryReader { proxy in
                HStack(spacing: 3) {
                    ForEach(Level.allCases) { level in
                        let count = stats.byLevel[level] ?? 0
                        if count > 0 {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(settings.palette.fill(level))
                                .frame(width: max(6, (proxy.size.width - 9) * Double(count) / Double(max(stats.logged, 1))))
                        }
                    }
                }
            }
            .frame(height: 22)
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                ForEach(Level.allCases) { level in
                    let count = stats.byLevel[level] ?? 0
                    GridRow {
                        Circle().fill(settings.palette.fill(level)).frame(width: 12, height: 12)
                        Text(level.name).font(.subheadline)
                        Text(verbatim: settings.scale.range(level)).font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Text(count, format: .number).font(.subheadline.weight(.bold)).monospacedDigit()
                    }
                }
            }
        }
        .card()
    }

    // MARK: Weekdays

    private struct WeekdayPoint: Identifiable {
        let weekday: Int
        let label: String
        let average: Double
        var id: Int { weekday }
    }

    private func weekdayCard(_ stats: PeriodStats) -> some View {
        let order = (0..<7).map { (settings.firstWeekday - 1 + $0) % 7 + 1 }
        let points = order.map { WeekdayPoint(weekday: $0, label: Fmt.shortWeekday($0), average: stats.weekdayAverage($0)) }
        let peak = points.max { $0.average < $1.average }
        return VStack(alignment: .leading, spacing: 12) {
            Text("By weekday").font(.headline)
            Text("Average drinks on logged days").font(.caption).foregroundStyle(.secondary)
            Chart(points) { point in
                BarMark(x: .value("Weekday", point.label), y: .value("Average", point.average))
                    .foregroundStyle(point.weekday == peak?.weekday && point.average > 0 ? settings.palette.fill(.moderate) : Theme.accent.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
            .chartXScale(domain: points.map(\.label))
            .frame(height: 150)
        }
        .card()
    }

    // MARK: Drink types

    private func typeCard(_ stats: PeriodStats) -> some View {
        let maxCount = max(stats.byType.values.max() ?? 1, 1)
        return VStack(alignment: .leading, spacing: 12) {
            Text("What you drank").font(.headline)
            ForEach(DrinkType.allCases) { type in
                let count = stats.byType[type] ?? 0
                if count > 0 {
                    HStack(spacing: 10) {
                        Text(verbatim: type.emoji).font(.title3)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(type.name).font(.subheadline)
                                Spacer()
                                Text(count, format: .number).font(.subheadline.weight(.bold)).monospacedDigit()
                            }
                            GeometryReader { proxy in
                                Capsule()
                                    .fill(Theme.accent.opacity(0.7))
                                    .frame(width: max(6, proxy.size.width * Double(count) / Double(maxCount)))
                            }
                            .frame(height: 6)
                        }
                    }
                }
            }
        }
        .card()
    }
}
