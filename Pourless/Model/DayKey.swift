import Foundation

/// One calendar day (Gregorian, device time zone), independent of the time of day.
///
/// Day arithmetic uses a plain day number (days since 1970-01-01), so moving
/// between days never trips over daylight-saving changes.
struct DayKey: Hashable, Comparable, Identifiable, Codable, Sendable {
    let year: Int
    let month: Int
    let day: Int

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    init(_ date: Date, calendar: Calendar = .gregorianLocal) {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        self.init(year: c.year ?? 1970, month: c.month ?? 1, day: c.day ?? 1)
    }

    /// Builds a day from its number of days since 1970-01-01.
    init(ordinal: Int) {
        let z = ordinal + 719_468
        let era = (z >= 0 ? z : z - 146_096) / 146_097
        let doe = z - era * 146_097
        let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365
        let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
        let mp = (5 * doy + 2) / 153
        let d = doy - (153 * mp + 2) / 5 + 1
        let m = mp < 10 ? mp + 3 : mp - 9
        let y = yoe + era * 400 + (m <= 2 ? 1 : 0)
        self.init(year: y, month: m, day: d)
    }

    static var today: DayKey { DayKey(Date()) }

    var id: Int { year * 10_000 + month * 100 + day }

    static func < (lhs: DayKey, rhs: DayKey) -> Bool { lhs.id < rhs.id }

    /// Days since 1970-01-01.
    var ordinal: Int {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let mp = (month + 9) % 12
        let doy = (153 * mp + 2) / 5 + day - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        return era * 146_097 + doe - 719_468
    }

    func adding(days n: Int) -> DayKey { DayKey(ordinal: ordinal + n) }

    func days(until other: DayKey) -> Int { other.ordinal - ordinal }

    /// 1 = Sunday … 7 = Saturday, the same convention as `Calendar`.
    var weekday: Int { ((ordinal % 7 + 7) % 7 + 4) % 7 + 1 }

    var monthKey: MonthKey { MonthKey(year: year, month: month) }

    /// Noon on this day, which is safe to format and to compare.
    func date(calendar: Calendar = .gregorianLocal) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? Date()
    }

    /// First day of the week containing this day.
    func startOfWeek(firstWeekday: Int) -> DayKey {
        adding(days: -((weekday - firstWeekday + 7) % 7))
    }

    var string: String { String(format: "%04d-%02d-%02d", year, month, day) }

    init?(string: String) {
        let parts = string.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1...12).contains(parts[1]), (1...31).contains(parts[2]) else { return nil }
        self.init(year: parts[0], month: parts[1], day: parts[2])
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        guard let key = DayKey(string: raw) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid day \(raw)")
        }
        self = key
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(string)
    }
}

struct MonthKey: Hashable, Comparable, Identifiable, Sendable {
    let year: Int
    let month: Int

    var id: Int { year * 100 + month }

    static func < (lhs: MonthKey, rhs: MonthKey) -> Bool { lhs.id < rhs.id }

    var first: DayKey { DayKey(year: year, month: month, day: 1) }
    var next: MonthKey { month == 12 ? MonthKey(year: year + 1, month: 1) : MonthKey(year: year, month: month + 1) }
    var previous: MonthKey { month == 1 ? MonthKey(year: year - 1, month: 12) : MonthKey(year: year, month: month - 1) }
    var dayCount: Int { first.days(until: next.first) }
    var last: DayKey { DayKey(year: year, month: month, day: dayCount) }
    var days: [DayKey] { (1...dayCount).map { DayKey(year: year, month: month, day: $0) } }

    /// Six rows of seven cells starting on `firstWeekday` (1 = Sunday). `nil` cells are padding.
    func weeks(firstWeekday: Int) -> [[DayKey?]] {
        let lead = (first.weekday - firstWeekday + 7) % 7
        var cells: [DayKey?] = Array(repeating: nil, count: lead) + days.map { Optional($0) }
        while cells.count < 42 { cells.append(nil) }
        return stride(from: 0, to: 42, by: 7).map { Array(cells[$0..<$0 + 7]) }
    }
}

extension Calendar {
    /// Gregorian calendar in the user's locale and time zone.
    static var gregorianLocal: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = .autoupdatingCurrent
        calendar.timeZone = .autoupdatingCurrent
        return calendar
    }
}
