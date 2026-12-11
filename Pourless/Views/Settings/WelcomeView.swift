import SwiftUI

/// First-launch screen: what the app does, the privacy promise, and the reminder.
struct WelcomeView: View {
    @Environment(AppSettings.self) private var settings

    @State private var wantsReminder = true
    @State private var tracksTypes = true
    @State private var wantsNotes = true
    @State private var time = Calendar.gregorianLocal.date(bySettingHour: 21, minute: 0, second: 0, of: Date()) ?? Date()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Image("Logo")
                    .resizable()
                    .frame(width: 84, height: 84)
                    .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
                    .accessibilityHidden(true)
                    .padding(.top, 12)

                VStack(alignment: .leading, spacing: 8) {
                    Text(verbatim: "Pourless")
                        .font(.system(size: 44, weight: .heavy, design: .rounded))
                    Text("A calm calendar for drinking less, or not at all.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 20) {
                    feature("hand.tap.fill", title: "One tap a day", text: "Log a dry day with a single tap, or count what you had.")
                    feature("circle.grid.3x3.fill", title: "See the pattern", text: "Every day becomes a coloured dot. Months and years tell the story.")
                    feature("lock.fill", title: "Private by design", text: "No account, no ads, no cloud. Your journal never leaves this iPhone.")
                }

                VStack(alignment: .leading, spacing: 14) {
                    Text("How do you want to log?").font(.headline)
                    Toggle(isOn: $tracksTypes) {
                        choice("Track drink types", detail: "Beer, wine, spirits and more, or just a total.")
                    }
                    Toggle(isOn: $wantsNotes) {
                        choice("Write notes", detail: "A short line about how the day went.")
                    }
                    Text("You can change these later in Settings.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .card()

                VStack(alignment: .leading, spacing: 12) {
                    Toggle("Remind me every day", isOn: $wantsReminder)
                        .font(.headline)
                    if wantsReminder {
                        DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    }
                }
                .card()

                Button {
                    finish()
                } label: {
                    Text("Get started")
                }
                .buttonStyle(PillButtonStyle(background: Theme.accent))

                Text("Pourless is a self-tracking tool, not medical advice.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }
            .padding(24)
            .contentColumn(maxWidth: Layout.readableWidth)
        }
        .background(Theme.background)
        .fontDesign(.rounded)
        .interactiveDismissDisabled()
    }

    private func feature(_ icon: String, title: LocalizedStringKey, text: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Theme.accent)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline)
                Text(text).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }

    private func choice(_ title: LocalizedStringKey, detail: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(detail).font(.subheadline).foregroundStyle(.secondary)
        }
    }

    private func finish() {
        settings.trackDrinkTypes = tracksTypes
        settings.showNotes = wantsNotes
        settings.reminderTime = time
        if wantsReminder {
            ReminderScheduler.shared.requestAuthorization { granted in
                settings.reminderEnabled = granted
            }
        }
        settings.hasOnboarded = true
    }
}
