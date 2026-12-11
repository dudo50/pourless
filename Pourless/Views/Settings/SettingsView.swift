import SwiftUI
import UniformTypeIdentifiers
import UserNotifications

struct SettingsView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(LogStore.self) private var store
    @Environment(AppRouter.self) private var router
    @Environment(\.openURL) private var openURL

    @State private var authorization: UNAuthorizationStatus = .notDetermined
    @State private var exporting = false
    @State private var importing = false
    @State private var confirmErase = false
    @State private var backup: BackupDocument?
    @State private var alert: String?

    static let sourceURL = URL(string: "https://github.com/dudo50/pourless")!

    var body: some View {
        @Bindable var settings = settings
        NavigationStack {
            Form {
                reminderSection
                liveTallySection

                Section {
                    Toggle("Track drink types", isOn: $settings.trackDrinkTypes)
                    if settings.trackDrinkTypes {
                        Picker("Quick tally drink", selection: $settings.quickAddType) {
                            ForEach(DrinkType.allCases) { type in
                                Text("\(type.emoji) \(Text(type.name))").tag(type)
                            }
                        }
                    }
                    Toggle("Write notes", isOn: $settings.showNotes)
                } header: {
                    Text("Logging")
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        if settings.trackDrinkTypes {
                            Text("The quick tally drink is added when you choose “Tally +1” after long-pressing the app icon.")
                        } else {
                            Text("You only count how many drinks you had. If you turn types back on, those drinks show as “Other”.")
                        }
                        if !settings.showNotes {
                            Text("Notes you already wrote are kept.")
                        }
                    }
                }

                Section {
                    Stepper(value: $settings.weeklyLimit, in: 0...70) {
                        LabeledContent("Weekly drink limit") {
                            limitText(settings.weeklyLimit)
                        }
                    }
                    Stepper(value: $settings.dryDaysGoal, in: 0...7) {
                        LabeledContent("Dry days per week") {
                            limitText(settings.dryDaysGoal)
                        }
                    }
                } header: {
                    Text("Goals")
                } footer: {
                    Text("Set a goal to zero to turn it off. Goals show on the Today screen.")
                }

                Section {
                    Picker("Colours", selection: $settings.palette) {
                        ForEach(Palette.allCases) { palette in
                            Text(palette.name).tag(palette)
                        }
                    }
                    Stepper(value: $settings.lightMax, in: 1...10) {
                        levelLabel(.light)
                    }
                    Stepper(value: $settings.moderateMax, in: (settings.lightMax + 1)...20) {
                        levelLabel(.moderate)
                    }
                    // Heavy starts one above the moderate maximum, so this moves the same line from the other side.
                    Stepper(value: Binding(
                        get: { settings.moderateMax + 1 },
                        set: { settings.moderateMax = $0 - 1 }
                    ), in: (settings.lightMax + 2)...21) {
                        levelLabel(.heavy)
                    }
                    Picker("Week starts on", selection: $settings.weekStart) {
                        Text("System setting").tag(0)
                        Text(verbatim: Calendar.gregorianLocal.standaloneWeekdaySymbols[1]).tag(2)
                        Text(verbatim: Calendar.gregorianLocal.standaloneWeekdaySymbols[0]).tag(1)
                    }
                } header: {
                    Text("Calendar")
                }

                Section {
                    Toggle("Include in iPhone backups", isOn: $settings.allowDeviceBackup)
                    Button {
                        do {
                            backup = BackupDocument(data: try store.exportData())
                            exporting = true
                        } catch {
                            alert = error.localizedDescription
                        }
                    } label: {
                        Label("Export backup file", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        importing = true
                    } label: {
                        Label("Import backup file", systemImage: "square.and.arrow.down")
                    }
                    Button(role: .destructive) {
                        confirmErase = true
                    } label: {
                        Label("Erase all entries", systemImage: "trash")
                    }
                    .disabled(store.entries.isEmpty)
                } header: {
                    Text("Your data")
                } footer: {
                    Text("Your journal is stored only on this iPhone. Pourless has no account, no server, no ads and no analytics. With backups off, use an exported file to move your journal to a new phone.")
                }

                Section {
                    LabeledContent("Version", value: Bundle.main.versionString)
                    Button {
                        openURL(Self.sourceURL)
                    } label: {
                        Label("Source code on GitHub", systemImage: "chevron.left.forwardslash.chevron.right")
                    }
                } header: {
                    Text("About")
                } footer: {
                    Text("Pourless is a self-tracking tool, not medical advice. If you are worried about your drinking, please talk to a doctor or a local support service.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .readableFormWidth()
            .navigationTitle("Settings")
            .task { refreshAuthorization() }
            .fileExporter(
                isPresented: $exporting,
                document: backup,
                contentType: .json,
                defaultFilename: "pourless-backup-\(DayKey.today.string)"
            ) { result in
                switch result {
                case .success:
                    router.showToast(String(localized: "Backup saved"))
                case .failure(let error):
                    alert = error.localizedDescription
                }
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url):
                    let scoped = url.startAccessingSecurityScopedResource()
                    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                    do {
                        let count = try store.importData(Data(contentsOf: url))
                        alert = String(localized: "Days imported: \(count)")
                    } catch {
                        alert = String(localized: "This file is not a Pourless backup.")
                    }
                case .failure(let error):
                    alert = error.localizedDescription
                }
            }
            .confirmationDialog("Erase all entries?", isPresented: $confirmErase, titleVisibility: .visible) {
                Button("Erase everything", role: .destructive) { store.eraseAll() }
            } message: {
                Text("This removes every logged day from this iPhone and cannot be undone. Export a backup first if you want to keep it.")
            }
            .alert(Text(verbatim: alert ?? ""), isPresented: Binding(get: { alert != nil }, set: { if !$0 { alert = nil } })) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    /// From iOS 26 the tally pops up with the reminder, so it needs the reminder on.
    private var liveTallySection: some View {
        let popsUp = LiveTally.popsUpWithReminder
        return Section {
            Toggle(isOn: Binding(
                get: { settings.liveTally },
                set: { on in
                    if !on {
                        Task { await LiveTally.shared.turnOff() }
                    } else if !LiveTally.shared.turnOn() {
                        router.showToast(String(localized: "Live Activities are turned off for Pourless in iOS Settings."))
                    }
                }
            )) {
                if popsUp {
                    Text("Pop up with reminder")
                } else {
                    Text("Show on Lock Screen")
                }
            }
            .disabled(popsUp && !settings.reminderEnabled)
        } header: {
            Text("Live tally")
        } footer: {
            if !popsUp {
                Text("Add drinks from the Lock Screen or a paired Apple Watch, without opening the app.")
            } else if settings.reminderEnabled {
                // iPhone SE, 11–14 and 16e have no Dynamic Island: the tally shows as a banner instead.
                if DeviceTraits.hasDynamicIsland {
                    Text("When your reminder arrives, a live tally opens in the Dynamic Island and stays on the Lock Screen, so you can add drinks without opening the app.")
                } else {
                    Text("When your reminder arrives, a live tally appears at the top of the screen and stays on the Lock Screen, so you can add drinks without opening the app.")
                }
            } else {
                Text("Turn on the daily reminder first. The live tally pops up with it.")
            }
        }
    }

    @ViewBuilder
    private var reminderSection: some View {
        @Bindable var settings = settings
        Section {
            Toggle("Daily reminder", isOn: Binding(
                get: { settings.reminderEnabled },
                set: { wanted in
                    if wanted {
                        ReminderScheduler.shared.requestAuthorization { granted in
                            settings.reminderEnabled = granted
                            refreshAuthorization()
                        }
                    } else {
                        settings.reminderEnabled = false
                    }
                }
            ))
            if settings.reminderEnabled {
                DatePicker("Time", selection: $settings.reminderTime, displayedComponents: .hourAndMinute)
                Toggle("Skip days already logged", isOn: $settings.reminderSkipLogged)
                Button("Send a test reminder") {
                    ReminderScheduler.shared.sendTest()
                    alert = String(localized: "A test reminder will arrive in 5 seconds. Lock your iPhone or go to the Home Screen to see it.")
                }
            }
            if authorization == .denied {
                Label("Notifications are off for Pourless in iOS Settings.", systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                Button("Open iOS Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
        } header: {
            Text("Reminder")
        } footer: {
            Text("Long-press a reminder to log a dry day without opening the app.")
        }
    }

    private func refreshAuthorization() {
        ReminderScheduler.shared.authorizationStatus { authorization = $0 }
    }

    private func limitText(_ value: Int) -> Text {
        value == 0 ? Text("Off") : Text(value, format: .number)
    }

    private func levelLabel(_ level: Level) -> some View {
        HStack(spacing: 10) {
            Circle().fill(settings.palette.fill(level)).frame(width: 14, height: 14)
            Text(level.name)
            Spacer()
            Text("\(settings.scale.range(level)) per day")
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}

struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    var data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

extension Bundle {
    var versionString: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}
