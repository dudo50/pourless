import SwiftUI

/// One day as a colored circle. Unlogged past days get a dashed outline.
struct DayDot: View {
    let day: DayKey
    let entry: DayEntry?
    let palette: Palette
    let scale: LevelScale
    var isToday = false
    var isFuture = false
    var showNumber = true
    var numberSize: CGFloat = 15

    var body: some View {
        let level = entry.map { scale.level($0.total) }
        ZStack {
            if let level {
                Circle().fill(palette.fill(level))
            } else {
                Circle().fill(isFuture ? Theme.emptyCell.opacity(0.5) : Theme.emptyCell)
                if showNumber && !isFuture {
                    Circle().strokeBorder(Color.secondary.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [2.5, 2.5]))
                }
            }
            if showNumber {
                Text(day.day, format: .number)
                    .font(.system(size: numberSize, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(level.map { palette.onFill($0) } ?? (isFuture ? Color.secondary.opacity(0.6) : Color.primary))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .overlay {
            if isToday {
                Circle()
                    .strokeBorder(Color.primary.opacity(0.85), lineWidth: showNumber ? 2 : 1.2)
                    .padding(showNumber ? -4 : -1.5)
            }
        }
        .overlay(alignment: .topTrailing) {
            if showNumber, let entry {
                if entry.total > 0 {
                    Text(entry.total, format: .number)
                        .font(.system(size: max(9, numberSize * 0.62), weight: .bold, design: .rounded))
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Theme.card, in: Capsule())
                        .overlay(Capsule().strokeBorder(Color.primary.opacity(0.12)))
                        .offset(x: 4, y: -4)
                } else if !entry.note.isEmpty {
                    Circle().fill(Theme.card).frame(width: 7, height: 7).offset(x: 1, y: 1)
                }
            }
        }
    }
}

extension DayEntry? {
    func accessibilitySummary(_ day: DayKey) -> String {
        let date = Fmt.longDay(day)
        guard let entry = self else { return String(localized: "\(date): not logged") }
        if entry.isDry { return String(localized: "\(date): dry day") }
        return String(localized: "\(date), drinks: \(entry.total)")
    }
}

/// A month as a 6×7 grid. Used on screen and in exported images.
struct MonthMatrix: View {
    let month: MonthKey
    let entries: [DayKey: DayEntry]
    let palette: Palette
    let scale: LevelScale
    let firstWeekday: Int
    let today: DayKey
    var spacing: CGFloat = 8
    var showNumbers = true
    var showWeekdays = true
    var numberSize: CGFloat = 15
    var onTap: ((DayKey) -> Void)?

    var body: some View {
        VStack(spacing: spacing) {
            if showWeekdays {
                HStack(spacing: spacing) {
                    ForEach(Array(Fmt.weekdaySymbols(firstWeekday: firstWeekday).enumerated()), id: \.offset) { _, symbol in
                        Text(symbol)
                            .font(.system(size: max(10, numberSize * 0.75), weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            ForEach(Array(month.weeks(firstWeekday: firstWeekday).enumerated()), id: \.offset) { _, week in
                HStack(spacing: spacing) {
                    ForEach(0..<7, id: \.self) { index in
                        if let day = week[index] {
                            cell(day)
                        } else {
                            Color.clear
                                .aspectRatio(1, contentMode: .fit)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func cell(_ day: DayKey) -> some View {
        let dot = DayDot(
            day: day,
            entry: entries[day],
            palette: palette,
            scale: scale,
            isToday: day == today,
            isFuture: day > today,
            showNumber: showNumbers,
            numberSize: numberSize
        )
        .frame(maxWidth: .infinity)

        if let onTap, day <= today {
            Button { onTap(day) } label: { dot }
                .buttonStyle(.plain)
                .accessibilityLabel(entries[day].accessibilitySummary(day))
        } else {
            dot.accessibilityLabel(entries[day].accessibilitySummary(day))
        }
    }
}

/// Swatches with the drink ranges for each kind of day.
struct LevelLegend: View {
    let palette: Palette
    let scale: LevelScale
    var fontSize: CGFloat = 12

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) { items }
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 6) {
                GridRow { item(.dry); item(.light) }
                GridRow { item(.moderate); item(.heavy) }
            }
        }
    }

    private var items: some View {
        ForEach(Level.allCases) { item($0) }
    }

    private func item(_ level: Level) -> some View {
        HStack(spacing: 5) {
            Circle().fill(palette.fill(level)).frame(width: fontSize, height: fontSize)
            Text(level.name).font(.system(size: fontSize, weight: .semibold, design: .rounded))
            Text(verbatim: scale.range(level))
                .font(.system(size: fontSize, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .fixedSize()
    }
}

/// Minus / count / plus control.
struct CountStepper: View {
    @Binding var value: Int
    var range: ClosedRange<Int> = 0...99

    var body: some View {
        HStack(spacing: 14) {
            Button {
                value = max(range.lowerBound, value - 1)
            } label: {
                Image(systemName: "minus")
                    .font(.headline)
                    .frame(width: 38, height: 38)
                    .background(Color.primary.opacity(0.07), in: Circle())
            }
            .disabled(value <= range.lowerBound)
            .accessibilityLabel(Text("Remove one"))

            Text(value, format: .number)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .monospacedDigit()
                .frame(minWidth: 28)
                .contentTransition(.numericText())

            Button {
                value = min(range.upperBound, value + 1)
            } label: {
                Image(systemName: "plus")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(Theme.accent, in: Circle())
            }
            .disabled(value >= range.upperBound)
            .accessibilityLabel(Text("Add one"))
        }
        .buttonStyle(.borderless)
        .animation(.snappy, value: value)
    }
}

/// A big number with a caption, used on the Insights screen.
struct StatTile: View {
    let title: LocalizedStringKey
    let value: String
    var detail: String?
    var color: Color = .primary

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(verbatim: value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(color)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            if let detail {
                Text(verbatim: detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        // Fills the row's height, so tiles line up when one title wraps to two lines.
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(16)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
