import ActivityKit
import Foundation
import Observation

/// Starts, schedules, updates and ends the Live Activity that counts drinks
/// from the Lock Screen and the Dynamic Island. Nothing is sent to a server:
/// there is no push token, and every update comes from this app on this iPhone.
///
/// From iOS 26 the tally is scheduled to pop up with each daily reminder and is
/// not there the rest of the day. Earlier versions can't schedule one, so there
/// the tally runs while the switch is on. Either way it leaves the compact
/// Dynamic Island empty.
@Observable
final class LiveTally {
    static let shared = LiveTally()

    private(set) var isRunning = false

    /// Live Activities last at most 8 hours; a tally older than that is stale.
    private let lifetime: TimeInterval = 8 * 60 * 60
    /// Reminders ahead that get a scheduled tally, so it still pops up on days the app isn't opened.
    private let scheduledAhead = 3
    /// Runs the work one job at a time, so overlapping refreshes can't schedule a tally twice.
    @ObservationIgnored private var queue: Task<Void, Never>?

    var isEnabledInSettings: Bool { ActivityAuthorizationInfo().areActivitiesEnabled }

    /// True from iOS 26, where the tally pops up with the reminder. Scheduling
    /// needs the iOS 26 SDK (Xcode 26), so an older Xcode builds the Lock Screen
    /// behaviour for every version instead.
    static var popsUpWithReminder: Bool {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) { return true }
        #endif
        return false
    }

    /// The Settings switch. Returns false, and leaves the switch off, if iOS refuses.
    @MainActor
    @discardableResult
    func turnOn() -> Bool {
        guard isEnabledInSettings else { return false }
        if Self.popsUpWithReminder {
            AppSettings.shared.liveTally = true
            sync()
            return true
        }
        guard start(day: .today) else { return false }
        AppSettings.shared.liveTally = true
        return true
    }

    /// The Settings switch.
    @MainActor
    func turnOff() async {
        AppSettings.shared.liveTally = false
        await end(includingScheduled: true)
    }

    /// The ✕ on the Lock Screen. With pop-ups it closes today's tally and keeps
    /// the coming ones; without them it turns the switch off.
    @MainActor
    func close() async {
        if Self.popsUpWithReminder {
            await end(includingScheduled: false)
        } else {
            await turnOff()
        }
    }

    /// Called when the app comes to the front. Before iOS 26, keeps a tally for
    /// today running while the switch is on (iOS ends each one after 8 hours, and
    /// at midnight the day moves on). From iOS 26 `sync()` does the scheduling.
    func resume() {
        guard !Self.popsUpWithReminder else { return }
        enqueue { [self] in
            let today = DayKey.today
            if AppSettings.shared.liveTally {
                let running = Activity<TallyAttributes>.activities.contains {
                    $0.activityState == .active && $0.attributes.day == today.string
                }
                if !running { start(day: today) }
            } else if !Activity<TallyAttributes>.activities.isEmpty {
                await end(includingScheduled: true)
            }
        }
    }

    /// Brings every tally, scheduled ones included, in line with the journal and settings.
    func sync() {
        enqueue { [self] in
            await update()
            #if compiler(>=6.2)
            if #available(iOS 26.0, *) { await schedulePopUps() }
            #endif
        }
    }

    private func enqueue(_ work: @escaping @MainActor () async -> Void) {
        Task { @MainActor in
            let previous = queue
            queue = Task { @MainActor in
                await previous?.value
                await work()
            }
        }
    }

    #if compiler(>=6.2)
    /// Keeps a tally scheduled for each of the next few reminders, and drops
    /// scheduled ones whose reminder moved or went away.
    @available(iOS 26.0, *)
    @MainActor
    private func schedulePopUps() async {
        var wanted: [String: (day: DayKey, date: Date)] = [:]
        if AppSettings.shared.liveTally && isEnabledInSettings {
            // A day whose tally already popped up doesn't get a second one if the reminder time moves.
            let shown = Set(Activity<TallyAttributes>.activities
                .filter { $0.activityState == .active || $0.activityState == .stale }
                .map(\.attributes.day))
            for slot in ReminderScheduler.shared.upcomingSlots(limit: scheduledAhead) where !shown.contains(slot.day.string) {
                wanted["\(slot.day.string) \(Int(slot.date.timeIntervalSince1970))"] = slot
            }
        }
        for activity in Activity<TallyAttributes>.activities where activity.activityState == .pending {
            if wanted.removeValue(forKey: activity.attributes.slot) == nil {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
        for (key, slot) in wanted.sorted(by: { $0.value.date < $1.value.date }) {
            let content = ActivityContent(state: Self.state(for: slot.day), staleDate: slot.date.addingTimeInterval(lifetime))
            do {
                _ = try Activity.request(
                    attributes: Self.attributes(day: slot.day, slot: key),
                    content: content,
                    pushType: nil,
                    style: .standard,
                    alertConfiguration: Self.popUpAlert,
                    start: slot.date
                )
            } catch {
                break // iOS limits how many can wait; the rest get scheduled on a later refresh.
            }
        }
        refreshRunning()
    }

    /// Shown with the pop-up. It is silent: the reminder notification that
    /// arrives at the same moment already plays a sound.
    @available(iOS 26.0, *)
    private static var popUpAlert: AlertConfiguration {
        AlertConfiguration(
            title: "Live tally",
            body: "Add drinks here without opening the app.",
            sound: .named("silence.caf")
        )
    }
    #endif

    /// Starts a tally for `day` now and then ends any other. Returns false if iOS refuses.
    @MainActor
    @discardableResult
    private func start(day: DayKey) -> Bool {
        guard isEnabledInSettings else { return false }
        let content = ActivityContent(state: Self.state(for: day), staleDate: Date().addingTimeInterval(lifetime))
        let previous = Activity<TallyAttributes>.activities
        do {
            _ = try Activity.request(attributes: Self.attributes(day: day), content: content, pushType: nil)
        } catch {
            return false
        }
        Task {
            for activity in previous {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            refreshRunning()
        }
        isRunning = true
        return true
    }

    /// A tally waiting for its reminder (iOS 26 and later).
    private static func isScheduled(_ activity: Activity<TallyAttributes>) -> Bool {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) { return activity.activityState == .pending }
        #endif
        return false
    }

    @MainActor
    private func end(includingScheduled: Bool) async {
        for activity in Activity<TallyAttributes>.activities {
            if !includingScheduled, Self.isScheduled(activity) { continue }
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        refreshRunning()
    }

    /// Called from the Live Activity buttons.
    @MainActor
    func apply(day raw: String, drink: String, change: Int) async {
        guard let day = DayKey(string: raw) else { return }
        let store = LogStore.shared
        var entry = store.entry(day) ?? DayEntry()
        if change > 0 {
            if let type = DrinkType(rawValue: drink) {
                entry[type] += change
            } else {
                entry.setTotal(entry.total + change)
            }
        } else if change < 0 {
            // Undo the quick tally drink first, so "+1 beer, −1" leaves the day as it was.
            let quick = AppSettings.shared.trackDrinkTypes ? AppSettings.shared.quickAddType : .other
            if entry[quick] > 0 {
                entry[quick] += change
            } else {
                entry.setTotal(entry.total + change)
            }
        }
        store.set(entry, for: day)
        await update()
    }

    @MainActor
    private func update() async {
        let now = Date()
        for activity in Activity<TallyAttributes>.activities {
            guard let day = DayKey(string: activity.attributes.day),
                  now.timeIntervalSince(day.date()) < 36 * 60 * 60 else {
                // A tally from an earlier day that the system has not removed yet.
                await activity.end(nil, dismissalPolicy: .immediate)
                continue
            }
            let content = ActivityContent(state: Self.state(for: day), staleDate: activity.content.staleDate)
            await activity.update(content)
        }
        refreshRunning()
    }

    @MainActor
    private func refreshRunning() {
        isRunning = Activity<TallyAttributes>.activities.contains { $0.activityState == .active }
    }

    @MainActor
    private static func state(for day: DayKey) -> TallyAttributes.ContentState {
        let settings = AppSettings.shared
        let entry = LogStore.shared.entry(day)
        let total = entry?.total ?? 0
        let level = settings.scale.level(total)
        let detail: String
        if entry == nil {
            detail = String(localized: "Not logged yet")
        } else if settings.trackDrinkTypes, let entry, total > 0 {
            detail = entry.breakdown
        } else {
            detail = String(localized: level.name)
        }
        // A day not logged yet gets a neutral badge, so it doesn't read as a dry day.
        let unlogged: UInt32 = 0x4A5A52
        return TallyAttributes.ContentState(
            total: total,
            totalText: String(localized: "\(total) drinks"),
            detail: detail,
            tint: entry == nil ? unlogged : settings.palette.hex(level),
            onTint: entry == nil ? 0xFFFFFF : settings.palette.onFillHex(level),
            quickDrink: settings.trackDrinkTypes ? settings.quickAddType.rawValue : TallyButton.any
        )
    }

    @MainActor
    private static func attributes(day: DayKey, slot: String = "") -> TallyAttributes {
        TallyAttributes(day: day.string, title: Fmt.longDay(day), labels: labels(), slot: slot)
    }

    @MainActor
    private static func labels() -> [String: String] {
        var labels: [String: String] = [
            TallyButton.any: String(localized: "Add a drink"),
            TallyButton.removeKey: String(localized: "Remove one"),
            TallyButton.endKey: String(localized: "Stop live tally"),
        ]
        for type in DrinkType.allCases {
            labels[type.rawValue] = String(localized: "Add one: \(String(localized: type.name))")
        }
        return labels
    }
}
