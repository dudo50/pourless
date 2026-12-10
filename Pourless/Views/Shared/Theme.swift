import SwiftUI
import UIKit

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }

    /// A color with separate light and dark appearances.
    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

enum Theme {
    static let accent = Color.accentColor
    static let background = Color.adaptive(light: 0xF3F0EA, dark: 0x0C1315)
    static let card = Color.adaptive(light: 0xFFFFFF, dark: 0x162024)
    static let emptyCell = Color.primary.opacity(0.07)
    static let cornerRadius: CGFloat = 24
}

/// Color sets for the four kinds of day. None of them is a plain traffic light.
enum Palette: String, CaseIterable, Identifiable, Sendable {
    case tide, dusk, ember

    var id: String { rawValue }

    var name: LocalizedStringResource {
        switch self {
        case .tide: "Tide"
        case .dusk: "Dusk"
        case .ember: "Ember"
        }
    }

    private var hexes: [UInt32] {
        switch self {
        case .tide: [0x1FA39A, 0xF2C65A, 0xE07A5F, 0x7A2E5C]
        case .dusk: [0x5A7DB5, 0xC2A9E0, 0xE58FAA, 0x6B2D5C]
        case .ember: [0x3D5A80, 0xFFD6A5, 0xFF924C, 0xD62839]
        }
    }

    func fill(_ level: Level) -> Color { Color(hex: hexes[level.rawValue]) }

    /// Text color that reads well on top of `fill(level)`.
    func onFill(_ level: Level) -> Color {
        let light: Set<Level> = self == .tide ? [.light] : [.light, .moderate]
        return light.contains(level) ? Color(hex: 0x2A2320) : .white
    }
}

extension View {
    /// The rounded card used across the app.
    func card(padding: CGFloat = 18) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
    }
}

/// The lower-case brand wordmark.
struct Wordmark: View {
    var size: CGFloat = 20
    var color: Color = Theme.accent

    var body: some View {
        HStack(spacing: size * 0.2) {
            Circle().fill(color).frame(width: size * 0.42, height: size * 0.42)
            Text(verbatim: "pourless")
                .font(.system(size: size, weight: .heavy, design: .rounded))
                .foregroundStyle(color)
        }
    }
}

/// Big pill-shaped button.
struct PillButtonStyle: ButtonStyle {
    var background: Color
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(foreground)
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(background, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

enum Fmt {
    /// Date style pinned to the Gregorian calendar, which the journal uses,
    /// so locales with another default calendar still match the grid.
    static var date: Date.FormatStyle {
        var style = Date.FormatStyle(locale: .autoupdatingCurrent, calendar: .gregorianLocal, timeZone: .autoupdatingCurrent)
        style.capitalizationContext = .standalone
        return style
    }

    static func weekdayName(_ day: DayKey) -> String {
        day.date().formatted(date.weekday(.wide))
    }

    static func fullDate(_ day: DayKey) -> String {
        day.date().formatted(date.day().month(.wide).year())
    }

    static func monthTitle(_ month: MonthKey) -> String {
        month.first.date().formatted(date.month(.wide).year())
    }

    static func monthShort(_ month: MonthKey) -> String {
        month.first.date().formatted(date.month(.abbreviated))
    }

    static func longDay(_ day: DayKey) -> String {
        day.date().formatted(date.weekday(.wide).day().month(.wide))
    }

    static func shortDay(_ day: DayKey) -> String {
        day.date().formatted(date.day().month(.abbreviated))
    }

    /// Very short weekday names starting on `firstWeekday`.
    static func weekdaySymbols(firstWeekday: Int) -> [String] {
        let symbols = Calendar.gregorianLocal.veryShortStandaloneWeekdaySymbols
        return (0..<7).map { symbols[(firstWeekday - 1 + $0) % 7] }
    }

    static func shortWeekday(_ weekday: Int) -> String {
        Calendar.gregorianLocal.shortStandaloneWeekdaySymbols[(weekday - 1) % 7]
    }

    static func decimal(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)))
    }

    static func percent(_ value: Double) -> String {
        value.formatted(.percent.precision(.fractionLength(0)))
    }
}
