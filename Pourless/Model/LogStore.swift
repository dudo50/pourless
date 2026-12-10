import Foundation
import Observation

/// The journal: every logged day, kept in one JSON file on this device.
///
/// Nothing here talks to a network. The file lives in Application Support and,
/// unless the user allows it, is excluded from iCloud and computer backups.
@Observable
final class LogStore {
    static let shared = LogStore()

    private(set) var entries: [DayKey: DayEntry] = [:]
    private(set) var lastError: String?

    /// Called after every change, used to refresh reminders and quick actions.
    @ObservationIgnored var onChange: (() -> Void)?
    @ObservationIgnored private let directory: URL
    @ObservationIgnored private let fileURL: URL

    init(directory: URL? = nil) {
        let base = directory ?? FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Pourless", isDirectory: true)
        self.directory = base
        self.fileURL = base.appendingPathComponent("journal.json")
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        load()
    }

    // MARK: Reading

    func entry(_ day: DayKey) -> DayEntry? { entries[day] }

    var firstDay: DayKey? { entries.keys.min() }

    // MARK: Writing

    func set(_ entry: DayEntry, for day: DayKey) {
        var entry = entry
        entry.updatedAt = .now
        entries[day] = entry
        commit()
    }

    func markDry(_ day: DayKey) {
        var entry = entries[day] ?? DayEntry()
        entry.counts = [:]
        set(entry, for: day)
    }

    /// Marks a day dry unless drinks are already logged for it, so a late tap on a
    /// reminder or shortcut can never wipe what was counted. Returns false if it left the day alone.
    @discardableResult
    func markDryIfNoDrinks(_ day: DayKey) -> Bool {
        if let entry = entries[day], !entry.isDry { return false }
        markDry(day)
        return true
    }

    func addDrink(_ type: DrinkType, on day: DayKey) {
        var entry = entries[day] ?? DayEntry()
        entry[type] += 1
        set(entry, for: day)
    }

    func remove(_ day: DayKey) {
        guard entries[day] != nil else { return }
        entries[day] = nil
        commit()
    }

    func eraseAll() {
        entries = [:]
        commit()
    }

    // MARK: Backup files

    struct Archive: Codable {
        var format = "pourless.journal"
        var version = 1
        var exportedAt = Date.now
        var entries: [String: DayEntry]
    }

    func exportData() throws -> Data {
        let archive = Archive(entries: Dictionary(uniqueKeysWithValues: entries.map { ($0.key.string, $0.value) }))
        return try Self.encoder.encode(archive)
    }

    /// Merges a backup into the journal. When both have the same day, the newer edit wins.
    /// Returns how many days were taken from the backup.
    @discardableResult
    func importData(_ data: Data) throws -> Int {
        let archive = try Self.decoder.decode(Archive.self, from: data)
        var imported = 0
        for (raw, entry) in archive.entries {
            guard let day = DayKey(string: raw) else { continue }
            if let existing = entries[day], existing.updatedAt > entry.updatedAt { continue }
            entries[day] = entry
            imported += 1
        }
        commit()
        return imported
    }

    /// Includes or excludes the journal folder from iCloud and computer backups.
    func setDeviceBackupAllowed(_ allowed: Bool) {
        var url = directory
        var values = URLResourceValues()
        values.isExcludedFromBackup = !allowed
        try? url.setResourceValues(values)
    }

    // MARK: File

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let archive = try Self.decoder.decode(Archive.self, from: Data(contentsOf: fileURL))
            var loaded: [DayKey: DayEntry] = [:]
            for (raw, entry) in archive.entries {
                if let day = DayKey(string: raw) { loaded[day] = entry }
            }
            entries = loaded
        } catch {
            lastError = error.localizedDescription
            // Keep the unreadable file so nothing is lost when the next save overwrites it.
            let copy = directory.appendingPathComponent("journal-unreadable-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.copyItem(at: fileURL, to: copy)
        }
    }

    private func commit() {
        do {
            try exportData().write(to: fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            lastError = nil
        } catch {
            lastError = error.localizedDescription
        }
        onChange?()
    }

    static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}
