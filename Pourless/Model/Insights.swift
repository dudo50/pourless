import Foundation

/// Numbers for one stretch of days.
struct PeriodStats {
    var start: DayKey
    var end: DayKey
    var dayCount = 0
    var logged = 0
    var dry = 0
    var drinking = 0
    var total = 0
    var heaviest: (day: DayKey, drinks: Int)?
    var byType: [DrinkType: Int] = [:]
    var byLevel: [Level: Int] = [:]
    /// Weekday (1 = Sunday) → (drinks, logged days)
    var byWeekday: [Int: (drinks: Int, days: Int)] = [:]

    var dryRate: Double { logged == 0 ? 0 : Double(dry) / Double(logged) }
    var perDrinkingDay: Double { drinking == 0 ? 0 : Double(total) / Double(drinking) }
    var perWeek: Double { logged == 0 ? 0 : Double(total) / Double(logged) * 7 }

    func weekdayAverage(_ weekday: Int) -> Double {
        guard let value = byWeekday[weekday], value.days > 0 else { return 0 }
        return Double(value.drinks) / Double(value.days)
    }
}

struct MonthTotal: Identifiable {
    let month: MonthKey
    let drinks: Int
    let dry: Int
    let logged: Int
    var id: Int { month.id }
}

enum Insights {
    static func period(_ entries: [DayKey: DayEntry], from start: DayKey, to end: DayKey, scale: LevelScale) -> PeriodStats {
        var stats = PeriodStats(start: start, end: end)
        guard start <= end else { return stats }
        var day = start
        while day <= end {
            stats.dayCount += 1
            if let entry = entries[day] {
                let drinks = entry.total
                stats.logged += 1
                stats.total += drinks
                if drinks == 0 { stats.dry += 1 } else { stats.drinking += 1 }
                if drinks > (stats.heaviest?.drinks ?? 0) { stats.heaviest = (day, drinks) }
                for type in DrinkType.allCases where entry[type] > 0 {
                    stats.byType[type, default: 0] += entry[type]
                }
                stats.byLevel[scale.level(drinks), default: 0] += 1
                let current = stats.byWeekday[day.weekday] ?? (0, 0)
                stats.byWeekday[day.weekday] = (current.drinks + drinks, current.days + 1)
            }
            day = day.adding(days: 1)
        }
        return stats
    }

    /// Current run of dry days ending today (or yesterday while today is still open),
    /// and the longest run ever. A day without an entry breaks a run.
    static func streaks(_ entries: [DayKey: DayEntry], today: DayKey) -> (current: Int, best: Int) {
        let dryOrdinals = entries.filter { $0.value.isDry }.keys.map(\.ordinal).sorted()
        var best = 0
        var run = 0
        var previous: Int?
        for ordinal in dryOrdinals {
            run = (previous == ordinal - 1) ? run + 1 : 1
            best = max(best, run)
            previous = ordinal
        }

        var cursor = entries[today] == nil ? today.adding(days: -1) : today
        var current = 0
        while let entry = entries[cursor], entry.isDry {
            current += 1
            cursor = cursor.adding(days: -1)
        }
        return (current, best)
    }

    static let milestones = [1, 3, 7, 14, 21, 30, 45, 60, 90, 120, 180, 270, 365, 500, 730, 1000]

    static func nextMilestone(after streak: Int) -> Int {
        milestones.first { $0 > streak } ?? (streak / 100 + 1) * 100
    }

    static func monthTotals(_ entries: [DayKey: DayEntry], from start: DayKey, to end: DayKey) -> [MonthTotal] {
        guard start <= end else { return [] }
        var month = start.monthKey
        var result: [MonthTotal] = []
        while month <= end.monthKey {
            var drinks = 0, dry = 0, logged = 0
            for day in month.days where day >= start && day <= end {
                guard let entry = entries[day] else { continue }
                logged += 1
                drinks += entry.total
                if entry.isDry { dry += 1 }
            }
            result.append(MonthTotal(month: month, drinks: drinks, dry: dry, logged: logged))
            month = month.next
        }
        return result
    }
}
