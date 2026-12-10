#if DEBUG
import Foundation

/// Debug-only launch arguments for screenshots and manual testing:
///   -demo                 fill an empty journal with sample days and skip the welcome screen
///   -tab calendar|insights|settings
///   -year                 open the calendar in year view
///   -open 2026-12-09      open the log sheet for a day
///   -export               open the share-image sheet
///   -reminder-in 2        set the daily reminder (and the live tally pop-up) to 2 minutes from now
enum DebugLaunch {
    static var arguments: [String] { ProcessInfo.processInfo.arguments }

    static func value(after flag: String) -> String? {
        guard let index = arguments.firstIndex(of: flag), index + 1 < arguments.count else { return nil }
        return arguments[index + 1]
    }

    static func apply() {
        let router = AppRouter.shared
        if arguments.contains("-demo") {
            AppSettings.shared.hasOnboarded = true
            if LogStore.shared.entries.isEmpty { seed() }
        }
        switch value(after: "-tab") {
        case "calendar": router.tab = .calendar
        case "insights": router.tab = .insights
        case "settings": router.tab = .settings
        default: break
        }
        if let raw = value(after: "-open"), let day = DayKey(string: raw) { router.editingDay = day }
        if arguments.contains("-export") { router.tab = .calendar; router.showExport = true }
        if let raw = value(after: "-reminder-in"), let minutes = Int(raw) {
            let time = Calendar.gregorianLocal.dateComponents([.hour, .minute], from: Date().addingTimeInterval(TimeInterval(minutes * 60)))
            AppSettings.shared.reminderEnabled = true
            AppSettings.shared.reminderMinutes = (time.hour ?? 0) * 60 + (time.minute ?? 0)
        }
    }

    static var startInYearView: Bool { arguments.contains("-year") }

    private static func seed() {
        let onChange = LogStore.shared.onChange
        LogStore.shared.onChange = nil
        defer { LogStore.shared.onChange = onChange }
        var generator = SeededGenerator(seed: 42)
        let today = DayKey.today
        for offset in 1...200 {
            let day = today.adding(days: -offset)
            if Int.random(in: 0..<100, using: &generator) < 6 { continue } // a few unlogged days
            var entry = DayEntry()
            let weekend = day.weekday == 6 || day.weekday == 7
            let roll = Int.random(in: 0..<100, using: &generator)
            if roll < (weekend ? 35 : 72) || (offset < 16 && offset > 1) {
                // dry
            } else {
                entry[.beer] = Int.random(in: 0...3, using: &generator)
                entry[.wine] = Int.random(in: 0...2, using: &generator)
                if roll > 90 { entry[.cocktail] = Int.random(in: 1...3, using: &generator) }
                if entry.total == 0 { entry[.spirits] = 1 }
            }
            LogStore.shared.set(entry, for: day)
        }
    }
}

struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
#endif
