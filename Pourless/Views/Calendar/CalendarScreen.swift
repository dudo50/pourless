import SwiftUI

struct CalendarScreen: View {
    @Environment(LogStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(AppRouter.self) private var router
    @Environment(\.layoutDirection) private var layoutDirection

    @State private var showYear = Self.startInYearView
    @State private var month = DayKey.today.monthKey
    @State private var year = DayKey.today.year
    @State private var width: CGFloat = 0

    private static var startInYearView: Bool {
        #if DEBUG
        DebugLaunch.startInYearView
        #else
        false
        #endif
    }

    var body: some View {
        @Bindable var router = router
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("View", selection: $showYear) {
                        Text("Month").tag(false)
                        Text("Year").tag(true)
                    }
                    .pickerStyle(.segmented)

                    if showYear {
                        yearSection
                    } else {
                        monthSection
                    }

                    LevelLegend(palette: settings.palette, scale: settings.scale)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
                .contentColumn()
                .readWidth($width)
            }
            .background(Theme.background)
            .navigationTitle("Calendar")
            .sheet(isPresented: $router.showExport) {
                ExportView(startWithYear: showYear, month: month, year: year)
            }
        }
    }

    // MARK: Month

    private var monthSection: some View {
        let today = router.today
        let stats = Insights.period(store.entries, from: month.first, to: min(month.last, today), scale: settings.scale)
        return AdaptiveColumns {
            VStack(spacing: 14) {
                PeriodHeader(
                    title: Fmt.monthTitle(month),
                    canGoBack: true,
                    canGoForward: month < today.monthKey,
                    back: { withAnimation(.snappy) { month = month.previous } },
                    forward: { withAnimation(.snappy) { month = month.next } }
                )
                MonthMatrix(
                    month: month,
                    entries: store.entries,
                    palette: settings.palette,
                    scale: settings.scale,
                    firstWeekday: settings.firstWeekday,
                    today: today,
                    spacing: 8,
                    onTap: { router.editingDay = $0 }
                )
                .id(month)
                .transition(.opacity)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 24).onEnded { value in
                        guard abs(value.translation.width) > abs(value.translation.height) * 1.5 else { return }
                        let forward = value.translation.width < 0
                        let rtl = layoutDirection == .rightToLeft
                        withAnimation(.snappy) {
                            if forward != rtl {
                                if month < today.monthKey { month = month.next }
                            } else {
                                month = month.previous
                            }
                        }
                    }
                )
            }
            .card(padding: 16)
        } secondary: {
            shareButton
            summaryRow(stats)
        }
    }

    // MARK: Year

    private var yearSection: some View {
        let today = router.today
        let start = DayKey(year: year, month: 1, day: 1)
        let end = min(DayKey(year: year, month: 12, day: 31), today)
        let stats = Insights.period(store.entries, from: start, to: end, scale: settings.scale)
        return VStack(spacing: 16) {
            VStack(spacing: 14) {
                PeriodHeader(
                    title: String(year),
                    canGoBack: true,
                    canGoForward: year < today.year,
                    back: { withAnimation(.snappy) { year -= 1 } },
                    forward: { withAnimation(.snappy) { year += 1 } }
                )
                // 3 months a row on phones, 4 or 6 on wide screens such as iPhone Duo.
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: Layout.yearColumns(for: width)), spacing: 16) {
                    ForEach(1...12, id: \.self) { number in
                        let key = MonthKey(year: year, month: number)
                        Button {
                            month = key
                            withAnimation(.snappy) { showYear = false }
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(verbatim: Fmt.monthShort(key))
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(key == today.monthKey ? Theme.accent : .primary)
                                MonthMatrix(
                                    month: key,
                                    entries: store.entries,
                                    palette: settings.palette,
                                    scale: settings.scale,
                                    firstWeekday: settings.firstWeekday,
                                    today: today,
                                    spacing: 2.5,
                                    showNumbers: false,
                                    showWeekdays: false
                                )
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(verbatim: Fmt.monthTitle(key)))
                    }
                }
            }
            .card(padding: 16)

            shareButton
                .frame(maxWidth: Layout.readableWidth)

            summaryRow(stats)
        }
    }

    /// Opens the recap image for the month or year on screen.
    private var shareButton: some View {
        Button {
            router.showExport = true
        } label: {
            Label("Share image", systemImage: "square.and.arrow.up")
        }
        .buttonStyle(PillButtonStyle(background: Theme.accent))
    }

    private func summaryRow(_ stats: PeriodStats) -> some View {
        HStack(spacing: 10) {
            StatTile(title: "Dry days", value: stats.dry.formatted(), color: settings.palette.fill(.dry))
            StatTile(title: "Drinks", value: stats.total.formatted())
            StatTile(title: "Logged", value: "\(stats.logged.formatted())/\(stats.dayCount.formatted())")
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

struct PeriodHeader: View {
    let title: String
    let canGoBack: Bool
    let canGoForward: Bool
    let back: () -> Void
    let forward: () -> Void

    var body: some View {
        HStack {
            Button(action: back) {
                Image(systemName: "chevron.backward")
                    .font(.headline)
                    .frame(width: 36, height: 36)
                    .background(Color.primary.opacity(0.06), in: Circle())
            }
            .disabled(!canGoBack)
            .accessibilityLabel(Text("Previous"))
            Spacer()
            Text(verbatim: title)
                .font(.title3.bold())
                .contentTransition(.numericText())
            Spacer()
            Button(action: forward) {
                Image(systemName: "chevron.forward")
                    .font(.headline)
                    .frame(width: 36, height: 36)
                    .background(Color.primary.opacity(0.06), in: Circle())
            }
            .disabled(!canGoForward)
            .accessibilityLabel(Text("Next"))
        }
        .buttonStyle(.plain)
    }
}
