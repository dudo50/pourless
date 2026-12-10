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

/// The brand colours: forest, sage, amber and terracotta, on a pale sage page.
enum Brand {
    static let forest: UInt32 = 0x2F5D50
    static let sage: UInt32 = 0x5A957A
    static let amber: UInt32 = 0xEDC66A
    static let terracotta: UInt32 = 0xE08A55
    static let brick: UInt32 = 0xA7432F
    static let cream: UInt32 = 0xF3EBD8
    /// Dark text for light fills.
    static let ink: UInt32 = 0x1D2A24
}

enum Theme {
    static let accent = Color.accentColor
    static let background = Color.adaptive(light: 0xEEF1EA, dark: 0x0E1612)
    static let card = Color.adaptive(light: 0xFFFFFF, dark: 0x17211C)
    static let emptyCell = Color.primary.opacity(0.07)
    static let cornerRadius: CGFloat = 24
}

/// Color sets for the four kinds of day. None of them is a plain traffic light.
enum Palette: String, CaseIterable, Identifiable, Sendable {
    case grove, dusk, ember

    var id: String { rawValue }

    var name: LocalizedStringResource {
        switch self {
        case .grove: "Grove"
        case .dusk: "Dusk"
        case .ember: "Ember"
        }
    }

    private var hexes: [UInt32] {
        switch self {
        case .grove: [Brand.sage, Brand.amber, Brand.terracotta, Brand.brick]
        case .dusk: [0x5A7DB5, 0xC2A9E0, 0xE58FAA, 0x6B2D5C]
        case .ember: [0x3D5A80, 0xFFD6A5, 0xFF924C, 0xD62839]
        }
    }

    func hex(_ level: Level) -> UInt32 { hexes[level.rawValue] }

    func fill(_ level: Level) -> Color { Color(hex: hex(level)) }

    /// Text colour that reads well on top of `fill(level)`.
    func onFillHex(_ level: Level) -> UInt32 {
        [.light, .moderate].contains(level) ? Brand.ink : 0xFFFFFF
    }

    func onFill(_ level: Level) -> Color { Color(hex: onFillHex(level)) }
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

/// The brand mark: the dot-calendar logo in small, then the name.
struct Wordmark: View {
    var size: CGFloat = 20
    var color: Color = Theme.accent

    var body: some View {
        HStack(spacing: size * 0.32) {
            DotGrid(color: color)
                .frame(width: size * 0.92, height: size * 0.92)
            Text(verbatim: "pourless")
                .font(.system(size: size, weight: .bold, design: .rounded))
                .foregroundStyle(color)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "Pourless"))
    }
}

/// The logo's three-by-three grid of days: mostly dry, one heavier day in
/// terracotta, and today (bottom right) still an open ring.
struct DotGrid: View {
    var color: Color
    var highlight = Color(hex: Brand.terracotta)

    var body: some View {
        Canvas { context, size in
            let step = min(size.width, size.height) / 3
            let radius = step * 0.36
            for row in 0..<3 {
                for col in 0..<3 {
                    let center = CGPoint(x: step * (CGFloat(col) + 0.5), y: step * (CGFloat(row) + 0.5))
                    let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                    if row == 2 && col == 2 {
                        let line = radius * 0.6
                        context.stroke(Path(ellipseIn: rect.insetBy(dx: line / 2, dy: line / 2)), with: .color(color), lineWidth: line)
                    } else {
                        context.fill(Path(ellipseIn: rect), with: .color(row == 0 && col == 2 ? highlight : color))
                    }
                }
            }
        }
        .accessibilityHidden(true)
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
