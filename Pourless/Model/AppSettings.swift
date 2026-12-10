import Foundation
import Observation

/// User preferences, kept in UserDefaults on this device.
@Observable
final class AppSettings {
    static let shared = AppSettings()

    @ObservationIgnored private let defaults: UserDefaults
    /// Observers fire during `init` with @Observable, so side effects wait until setup is done.
    @ObservationIgnored private var ready = false

    var reminderEnabled: Bool { didSet { save(reminderEnabled, .reminderEnabled); remindersChanged() } }
    /// Minutes after midnight.
    var reminderMinutes: Int { didSet { save(reminderMinutes, .reminderMinutes); remindersChanged() } }
    var reminderSkipLogged: Bool { didSet { save(reminderSkipLogged, .reminderSkipLogged); remindersChanged() } }

    var palette: Palette { didSet { save(palette.rawValue, .palette) } }
    var lightMax: Int {
        didSet {
            save(lightMax, .lightMax)
            if ready, moderateMax <= lightMax { moderateMax = lightMax + 1 }
        }
    }
    var moderateMax: Int { didSet { save(moderateMax, .moderateMax) } }
    /// 0 = system default, 1 = Sunday, 2 = Monday.
    var weekStart: Int { didSet { save(weekStart, .weekStart) } }
    var quickAddType: DrinkType { didSet { save(quickAddType.rawValue, .quickAddType); if ready { QuickActions.install() } } }
    /// Off: only the number of drinks is counted, with no beer, wine, spirits and so on.
    var trackDrinkTypes: Bool { didSet { save(trackDrinkTypes, .trackDrinkTypes); if ready { AppServices.refresh() } } }
    /// Off: the note field is hidden when logging a day. Notes already written are kept.
    var showNotes: Bool { didSet { save(showNotes, .showNotes) } }
    /// On: today's tally is kept on the Lock Screen and in the Dynamic Island.
    var liveTally: Bool { didSet { save(liveTally, .liveTally) } }

    /// Drinks per week; 0 turns the goal off.
    var weeklyLimit: Int { didSet { save(weeklyLimit, .weeklyLimit) } }
    /// Dry days per week; 0 turns the goal off.
    var dryDaysGoal: Int { didSet { save(dryDaysGoal, .dryDaysGoal) } }

    var allowDeviceBackup: Bool {
        didSet {
            save(allowDeviceBackup, .allowDeviceBackup)
            if ready { LogStore.shared.setDeviceBackupAllowed(allowDeviceBackup) }
        }
    }
    var hasOnboarded: Bool { didSet { save(hasOnboarded, .hasOnboarded) } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Key.reminderEnabled.rawValue: false,
            Key.reminderMinutes.rawValue: 21 * 60,
            Key.reminderSkipLogged.rawValue: true,
            Key.palette.rawValue: Palette.grove.rawValue,
            Key.lightMax.rawValue: 2,
            Key.moderateMax.rawValue: 4,
            Key.weekStart.rawValue: 0,
            Key.quickAddType.rawValue: DrinkType.beer.rawValue,
            Key.trackDrinkTypes.rawValue: true,
            Key.showNotes.rawValue: true,
            Key.liveTally.rawValue: false,
            Key.weeklyLimit.rawValue: 0,
            Key.dryDaysGoal.rawValue: 0,
            Key.allowDeviceBackup.rawValue: false,
            Key.hasOnboarded.rawValue: false,
        ])
        reminderEnabled = defaults.bool(forKey: Key.reminderEnabled.rawValue)
        reminderMinutes = defaults.integer(forKey: Key.reminderMinutes.rawValue)
        reminderSkipLogged = defaults.bool(forKey: Key.reminderSkipLogged.rawValue)
        palette = Palette(rawValue: defaults.string(forKey: Key.palette.rawValue) ?? "") ?? .grove
        lightMax = max(1, defaults.integer(forKey: Key.lightMax.rawValue))
        moderateMax = defaults.integer(forKey: Key.moderateMax.rawValue)
        weekStart = defaults.integer(forKey: Key.weekStart.rawValue)
        quickAddType = DrinkType(rawValue: defaults.string(forKey: Key.quickAddType.rawValue) ?? "") ?? .beer
        trackDrinkTypes = defaults.bool(forKey: Key.trackDrinkTypes.rawValue)
        showNotes = defaults.bool(forKey: Key.showNotes.rawValue)
        liveTally = defaults.bool(forKey: Key.liveTally.rawValue)
        weeklyLimit = defaults.integer(forKey: Key.weeklyLimit.rawValue)
        dryDaysGoal = defaults.integer(forKey: Key.dryDaysGoal.rawValue)
        allowDeviceBackup = defaults.bool(forKey: Key.allowDeviceBackup.rawValue)
        hasOnboarded = defaults.bool(forKey: Key.hasOnboarded.rawValue)
        if moderateMax <= lightMax { moderateMax = lightMax + 1 }
        ready = true
    }

    var scale: LevelScale { LevelScale(lightMax: lightMax, moderateMax: moderateMax) }

    /// 1 = Sunday … 7 = Saturday.
    var firstWeekday: Int { weekStart == 0 ? Calendar.autoupdatingCurrent.firstWeekday : weekStart }

    /// The reminder time as a date today, for `DatePicker`.
    var reminderTime: Date {
        get {
            Calendar.gregorianLocal.date(bySettingHour: reminderMinutes / 60, minute: reminderMinutes % 60, second: 0, of: Date()) ?? Date()
        }
        set {
            let c = Calendar.gregorianLocal.dateComponents([.hour, .minute], from: newValue)
            reminderMinutes = (c.hour ?? 21) * 60 + (c.minute ?? 0)
        }
    }

    private func save(_ value: Any, _ key: Key) {
        guard ready else { return }
        defaults.set(value, forKey: key.rawValue)
    }

    private func remindersChanged() {
        guard ready else { return }
        // The live tally pops up with the reminder, so it follows these settings too.
        AppServices.refresh()
    }

    private enum Key: String {
        case reminderEnabled, reminderMinutes, reminderSkipLogged
        case palette, lightMax, moderateMax, weekStart, quickAddType, trackDrinkTypes, showNotes, liveTally
        case weeklyLimit, dryDaysGoal, allowDeviceBackup, hasOnboarded
    }
}
