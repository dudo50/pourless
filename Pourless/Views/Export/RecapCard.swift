import SwiftUI

/// The shareable picture of a month or a year. Rendered to an image on device.
/// Uses fixed sizes so the picture looks the same whatever the text size setting.
struct RecapCard: View {
    enum Period: Hashable {
        case month(MonthKey)
        case year(Int)
    }

    let period: Period
    let entries: [DayKey: DayEntry]
    let palette: Palette
    let scale: LevelScale
    let firstWeekday: Int
    let today: DayKey
    let dark: Bool
    let showStats: Bool

    private var ink: Color { dark ? .white : Color(hex: 0x15242A) }
    private var muted: Color { ink.opacity(0.6) }
    private var accent: Color { dark ? Color(hex: 0x6FD3C6) : Color(hex: 0x1F7A80) }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            switch period {
            case .month(let month):
                MonthMatrix(
                    month: month,
                    entries: entries,
                    palette: palette,
                    scale: scale,
                    firstWeekday: firstWeekday,
                    today: today,
                    spacing: 7,
                    numberSize: 13
                )
            case .year(let year):
                Grid(horizontalSpacing: 16, verticalSpacing: 12) {
                    ForEach(0..<4, id: \.self) { row in
                        GridRow {
                            ForEach(1...3, id: \.self) { column in
                                miniMonth(MonthKey(year: year, month: row * 3 + column))
                            }
                        }
                    }
                }
            }
            LevelLegend(palette: palette, scale: scale, fontSize: 10)
                .frame(maxWidth: .infinity)
            if showStats {
                statsRow
            }
            HStack {
                Spacer()
                Text("Tracked privately with Pourless")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(muted)
            }
        }
        .padding(24)
        .frame(width: 360)
        .background(background)
        .environment(\.colorScheme, dark ? .dark : .light)
        .foregroundStyle(ink)
        .fontDesign(.rounded)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Wordmark(size: 14, color: accent)
            switch period {
            case .month(let month):
                Text(verbatim: Fmt.monthTitle(month))
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                Text("My month, one dot a day")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(muted)
            case .year(let year):
                Text(verbatim: String(year))
                    .font(.system(size: 44, weight: .heavy, design: .rounded))
                Text("My year, one dot a day")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(muted)
            }
        }
    }

    private func miniMonth(_ month: MonthKey) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: Fmt.monthShort(month))
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(muted)
            MonthMatrix(
                month: month,
                entries: entries,
                palette: palette,
                scale: scale,
                firstWeekday: firstWeekday,
                today: today,
                spacing: 2,
                showNumbers: false,
                showWeekdays: false
            )
        }
    }

    private var stats: PeriodStats {
        let start: DayKey
        let end: DayKey
        switch period {
        case .month(let month):
            start = month.first
            end = month.last
        case .year(let year):
            start = DayKey(year: year, month: 1, day: 1)
            end = DayKey(year: year, month: 12, day: 31)
        }
        return Insights.period(entries, from: start, to: min(end, today), scale: scale)
    }

    private var bestRun: Int {
        let s = stats
        var best = 0
        var run = 0
        var day = s.start
        while day <= s.end {
            if entries[day]?.isDry == true { run += 1; best = max(best, run) } else { run = 0 }
            day = day.adding(days: 1)
        }
        return best
    }

    private var statsRow: some View {
        let s = stats
        return HStack(spacing: 0) {
            stat(value: s.dry, label: "Dry days", color: palette.fill(.dry))
            stat(value: s.total, label: "Drinks", color: ink)
            stat(value: bestRun, label: "Longest dry run", color: ink)
        }
        .padding(.vertical, 12)
        .background(ink.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func stat(value: Int, label: LocalizedStringKey, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value, format: .number)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private var background: some View {
        LinearGradient(
            colors: dark ? [Color(hex: 0x0E1B1F), Color(hex: 0x15292E)] : [Color(hex: 0xFBF8F2), Color(hex: 0xEDE7DC)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
