import ActivityKit
import AppIntents
import Foundation

// Compiled into both the app and the widget extension.
//
// The widget extension only draws the Live Activity. Every word it shows is
// localized by the app and passed in here, so the extension needs no strings of
// its own. The buttons run `LiveActivityIntent`s, which iOS performs in the
// app's process: the journal never leaves the app's own container.

/// A running count of drinks for one day, on the Lock Screen and in the Dynamic Island.
struct TallyAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var total: Int
        /// "3 drinks"
        var totalText: String
        /// "🍺 2 · 🍷 1", or the level name when drink types are off.
        var detail: String
        /// Fill colour of the day's level, and the text colour that reads on it.
        var tint: UInt32
        var onTint: UInt32
        /// What the +1 button adds: a `DrinkType` raw value, or `TallyButton.any`.
        var quickDrink: String
    }

    /// The day the drinks are counted on, "yyyy-MM-dd". A night out that runs
    /// past midnight still counts on the evening it started.
    var day: String
    /// "Thursday, 10 December"
    var title: String
    /// Accessibility labels, keyed by `TallyButton.labelKey`.
    var labels: [String: String]
    /// The reminder this tally pops up with (day and time); empty for one started straight away.
    var slot: String = ""
}

enum TallyButton {
    /// A drink with no type, for people who only count the total.
    static let any = "any"
    static let removeKey = "remove"
    static let endKey = "end"
}

/// Adds or removes one drink from the tally.
struct ChangeTallyIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Change live tally"
    static let isDiscoverable = false

    @Parameter(title: "Tally day") var day: String
    @Parameter(title: "Tally drink") var drink: String
    @Parameter(title: "Tally change") var change: Int

    init() {}

    init(day: String, drink: String, change: Int) {
        self.day = day
        self.drink = drink
        self.change = change
    }

    func perform() async throws -> some IntentResult {
        #if !WIDGET_EXTENSION
        await LiveTally.shared.apply(day: day, drink: drink, change: change)
        #endif
        return .result()
    }
}

/// Ends the Live Activity.
struct EndTallyIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "End live tally"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        #if !WIDGET_EXTENSION
        await LiveTally.shared.close()
        #endif
        return .result()
    }
}
