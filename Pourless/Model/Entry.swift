import Foundation

enum DrinkType: String, CaseIterable, Identifiable, Codable, Sendable {
    case beer, wine, spirits, cocktail, other

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .beer: "🍺"
        case .wine: "🍷"
        case .spirits: "🥃"
        case .cocktail: "🍸"
        case .other: "🥂"
        }
    }

    var name: LocalizedStringResource {
        switch self {
        case .beer: "Beer"
        case .wine: "Wine"
        case .spirits: "Spirits"
        case .cocktail: "Cocktail"
        case .other: "Other"
        }
    }
}

/// What was logged for one day. A day with an entry and zero drinks is a dry day.
struct DayEntry: Codable, Equatable, Sendable {
    /// Drink counts keyed by `DrinkType.rawValue`. Unknown keys from newer versions are kept.
    var counts: [String: Int]
    var note: String
    var updatedAt: Date

    init(counts: [String: Int] = [:], note: String = "", updatedAt: Date = .now) {
        self.counts = counts
        self.note = note
        self.updatedAt = updatedAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        counts = try c.decodeIfPresent([String: Int].self, forKey: .counts) ?? [:]
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        updatedAt = try c.decodeIfPresent(Date.self, forKey: .updatedAt) ?? .distantPast
    }

    var total: Int { counts.values.reduce(0) { $0 + max($1, 0) } }
    var isDry: Bool { total == 0 }

    subscript(type: DrinkType) -> Int {
        get { counts[type.rawValue] ?? 0 }
        set { counts[type.rawValue] = newValue > 0 ? newValue : nil }
    }

    /// Sets the number of drinks without choosing a type, for people who only count.
    /// New drinks go to `.other`; when lowering, `.other` goes first, so types already noted survive.
    mutating func setTotal(_ newTotal: Int) {
        var change = max(newTotal, 0) - total
        if change > 0 {
            self[.other] += change
            return
        }
        for type in DrinkType.allCases.reversed() where change < 0 {
            let removed = min(self[type], -change)
            self[type] -= removed
            change += removed
        }
    }

    /// "🍺 2 · 🍷 1"
    var breakdown: String {
        DrinkType.allCases
            .filter { self[$0] > 0 }
            .map { "\($0.emoji) \(self[$0].formatted())" }
            .joined(separator: "  ·  ")
    }
}

enum Level: Int, CaseIterable, Identifiable, Sendable {
    case dry, light, moderate, heavy

    var id: Int { rawValue }

    var name: LocalizedStringResource {
        switch self {
        case .dry: "Dry"
        case .light: "Light"
        case .moderate: "Moderate"
        case .heavy: "Heavy"
        }
    }
}

/// How many drinks make a day light, moderate or heavy. Set by the user.
struct LevelScale: Equatable, Hashable, Sendable {
    var lightMax: Int
    var moderateMax: Int

    func level(_ drinks: Int) -> Level {
        if drinks <= 0 { return .dry }
        if drinks <= lightMax { return .light }
        if drinks <= moderateMax { return .moderate }
        return .heavy
    }

    func range(_ level: Level) -> String {
        func n(_ value: Int) -> String { value.formatted() }
        switch level {
        case .dry: return n(0)
        case .light: return lightMax <= 1 ? n(1) : "\(n(1))–\(n(lightMax))"
        case .moderate: return moderateMax <= lightMax + 1 ? n(moderateMax) : "\(n(lightMax + 1))–\(n(moderateMax))"
        case .heavy: return "\(n(moderateMax + 1))+"
        }
    }
}
