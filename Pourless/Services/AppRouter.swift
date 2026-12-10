import Foundation
import Observation
import UIKit

enum AppTab: Hashable {
    case today, calendar, insights, settings
}

struct Toast: Identifiable, Equatable {
    let id = UUID()
    let text: String
}

/// App-wide navigation state, shared with notification and quick-action handlers.
@Observable
final class AppRouter {
    static let shared = AppRouter()

    var tab: AppTab = .today
    var editingDay: DayKey?
    var showExport = false
    var toast: Toast?
    /// Refreshed when the app becomes active and when the date changes.
    var today = DayKey.today

    @ObservationIgnored private var dayObserver: NSObjectProtocol?

    init() {
        dayObserver = NotificationCenter.default.addObserver(
            forName: .NSCalendarDayChanged, object: nil, queue: .main
        ) { [weak self] _ in
            self?.refreshToday()
        }
    }

    func refreshToday() {
        let now = DayKey.today
        if now != today { today = now }
    }

    func open(_ day: DayKey) {
        tab = .today
        editingDay = day
    }

    func showToast(_ text: String) {
        let toast = Toast(text: text)
        self.toast = toast
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) { [weak self] in
            if self?.toast?.id == toast.id { self?.toast = nil }
        }
    }
}

/// Home Screen quick actions (long-press the app icon): log without opening a screen.
enum QuickActions {
    static let dryToday = "pourless.quick.dry"
    static let tally = "pourless.quick.tally"
    static let openToday = "pourless.quick.open"

    static func install() {
        let store = LogStore.shared
        let settings = AppSettings.shared
        let type = settings.quickAddType
        let todayTotal = store.entry(.today)?.total ?? 0
        UIApplication.shared.shortcutItems = [
            UIApplicationShortcutItem(
                type: dryToday,
                localizedTitle: String(localized: "Log a dry day"),
                localizedSubtitle: String(localized: "Today"),
                icon: UIApplicationShortcutIcon(systemImageName: "drop.fill")
            ),
            UIApplicationShortcutItem(
                type: tally,
                localizedTitle: settings.trackDrinkTypes ? String(localized: "Tally +1 \(type.emoji)") : String(localized: "Add a drink"),
                localizedSubtitle: String(localized: "Today so far: \(todayTotal)"),
                icon: UIApplicationShortcutIcon(systemImageName: "plus.circle.fill")
            ),
            UIApplicationShortcutItem(
                type: openToday,
                localizedTitle: String(localized: "Edit today"),
                localizedSubtitle: nil,
                icon: UIApplicationShortcutIcon(systemImageName: "square.and.pencil")
            ),
        ]
    }

    static func handle(_ item: UIApplicationShortcutItem) {
        let router = AppRouter.shared
        let store = LogStore.shared
        let today = DayKey.today
        switch item.type {
        case dryToday:
            router.tab = .today
            if store.markDryIfNoDrinks(today) {
                router.showToast(String(localized: "Dry day logged 💧"))
            } else {
                // Drinks are already logged today: show them rather than wipe them.
                router.open(today)
            }
        case tally:
            let settings = AppSettings.shared
            router.tab = .today
            if settings.trackDrinkTypes {
                let type = settings.quickAddType
                store.addDrink(type, on: today)
                let total = store.entry(today)?.total ?? 0
                router.showToast(String(localized: "\(type.emoji) added · today: \(total)"))
            } else {
                var entry = store.entry(today) ?? DayEntry()
                entry.setTotal(entry.total + 1)
                store.set(entry, for: today)
                router.showToast(String(localized: "Drink added · today: \(entry.total)"))
            }
        case openToday:
            router.open(today)
        default:
            break
        }
    }
}

enum AppServices {
    /// Brings reminders and quick actions in line with the journal and settings.
    static func refresh() {
        AppRouter.shared.refreshToday()
        ReminderScheduler.shared.reschedule()
        QuickActions.install()
        LiveTally.shared.sync()
    }
}
