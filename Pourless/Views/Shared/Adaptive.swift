import SwiftUI
import UIKit

/// Widths that decide how screens lay out. Points, not pixels.
///
/// - Compact phones (iPhone SE, mini, 12–17): one column, full width.
/// - Wide screens (iPhone Duo open, Pro Max in landscape): two columns,
///   centred, never wider than `maxContentWidth`, so dots and cards don't
///   stretch across a 7.6-inch display.
enum Layout {
    /// A single column of cards or a settings form is centred once the screen is wider than this.
    static let readableWidth: CGFloat = 620
    /// From this width, Today, Calendar and Insights use two columns.
    static let twoColumnWidth: CGFloat = 700
    /// The widest any screen's content gets.
    static let maxContentWidth: CGFloat = 1060
    /// Below this height (iPhone SE, any phone in landscape) headers and rings shrink a little.
    static let shortHeight: CGFloat = 700

    /// Months per row in the year view.
    static func yearColumns(for width: CGFloat) -> Int {
        switch width {
        case ..<560: 3
        case ..<820: 4
        default: 6
        }
    }
}

extension View {
    /// Reports the width this view is given, to drive adaptive layouts.
    func readWidth(_ width: Binding<CGFloat>) -> some View {
        onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width.wrappedValue = $0 }
    }

    /// Centres scroll content and caps its width on wide screens.
    func contentColumn(maxWidth: CGFloat = Layout.maxContentWidth) -> some View {
        frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
    }

    /// Keeps a `Form` at a readable width on wide screens, with the grouped
    /// background still filling the whole screen.
    func readableFormWidth() -> some View {
        modifier(ReadableFormMargins())
    }
}

private struct ReadableFormMargins: ViewModifier {
    @State private var width: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .contentMargins(.horizontal, max(0, (width - Layout.readableWidth) / 2), for: .scrollContent)
            .readWidth($width)
    }
}

/// Two stacks of cards side by side on wide screens, one stack on phones.
/// On a phone the primary cards come first, then the secondary ones.
struct AdaptiveColumns<Primary: View, Secondary: View>: View {
    var spacing: CGFloat = 16
    @ViewBuilder var primary: Primary
    @ViewBuilder var secondary: Secondary

    @State private var width: CGFloat = 0

    var body: some View {
        Group {
            if width >= Layout.twoColumnWidth {
                HStack(alignment: .top, spacing: spacing) {
                    // Each column keeps its own height, so a pill button in the
                    // shorter one doesn't stretch to match the taller one.
                    VStack(spacing: spacing) { primary }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                    VStack(spacing: spacing) { secondary }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                }
            } else {
                VStack(spacing: spacing) {
                    primary
                    secondary
                }
            }
        }
        .frame(maxWidth: .infinity)
        .readWidth($width)
    }
}

/// What the screen has, for wording and sizing that depend on the model.
enum DeviceTraits {
    /// True on iPhones with a Dynamic Island (iPhone 14 Pro and later, iPhone
    /// Duo). There is no public API, so this reads the safe area: the island
    /// needs at least 51 points at the top in portrait, or on the side in
    /// landscape. Notched iPhones have 44–50, Home-button iPhones 20.
    @MainActor
    static var hasDynamicIsland: Bool {
        guard UIDevice.current.userInterfaceIdiom == .phone else { return false }
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
        guard let window = windows.first(where: \.isKeyWindow) ?? windows.first else { return false }
        let insets = window.safeAreaInsets
        return max(insets.top, insets.left, insets.right) >= 51
    }
}
