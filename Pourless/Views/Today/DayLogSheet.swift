import SwiftUI

/// Log or edit one day.
struct DayLogSheet: View {
    let day: DayKey
    @Environment(LogStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    @State private var draft = DayEntry()
    @State private var exists = false
    @State private var loaded = false
    @State private var confirmRemove = false

    /// A day nobody has logged yet: zero drinks here does not mean dry until the user says so.
    private var isBlank: Bool { !exists && draft.isDry }
    private var hasNote: Bool { !draft.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var canSave: Bool { exists || !draft.isDry || hasNote }
    /// The dry button shows as chosen only for a day already logged as dry.
    private var markedDry: Bool { exists && draft.isDry }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summary

                    Button(action: saveDry) {
                        Label("No drinks — dry day", systemImage: markedDry ? "checkmark.circle.fill" : "drop")
                    }
                    .buttonStyle(PillButtonStyle(
                        background: markedDry ? settings.palette.fill(.dry) : Color.primary.opacity(0.07),
                        foreground: markedDry ? settings.palette.onFill(.dry) : .primary
                    ))

                    if settings.trackDrinkTypes {
                        VStack(spacing: 0) {
                            ForEach(DrinkType.allCases) { type in
                                HStack(spacing: 12) {
                                    Text(verbatim: type.emoji).font(.title2)
                                    Text(type.name).font(.body.weight(.medium))
                                    Spacer()
                                    CountStepper(value: Binding(
                                        get: { draft[type] },
                                        set: { draft[type] = $0 }
                                    ))
                                }
                                .padding(.vertical, 10)
                                if type != DrinkType.allCases.last {
                                    Divider()
                                }
                            }
                        }
                        .card(padding: 14)
                    } else {
                        HStack(spacing: 12) {
                            Image(systemName: "wineglass.fill")
                                .font(.title2)
                                .foregroundStyle(Theme.accent)
                            Text("Drinks").font(.body.weight(.medium))
                            Spacer()
                            CountStepper(value: Binding(
                                get: { draft.total },
                                set: { draft.setTotal($0) }
                            ))
                        }
                        .padding(.vertical, 10)
                        .card(padding: 14)
                    }

                    if settings.showNotes {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Note").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                            TextField("How did it go? (optional)", text: $draft.note, axis: .vertical)
                                .lineLimit(2...6)
                        }
                        .card(padding: 14)
                    }

                    if exists {
                        Button(role: .destructive) {
                            confirmRemove = true
                        } label: {
                            Text("Remove this entry").frame(maxWidth: .infinity)
                        }
                        .padding(.top, 4)
                    }
                }
                .padding(16)
                .contentColumn(maxWidth: Layout.readableWidth)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background)
            .navigationTitle(Text(verbatim: Fmt.longDay(day)))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    // Long dates in some languages would otherwise be cut off between the buttons.
                    Text(verbatim: Fmt.longDay(day))
                        .font(.headline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.set(draft, for: day)
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .disabled(!canSave)
                }
            }
            .confirmationDialog("Remove this entry?", isPresented: $confirmRemove, titleVisibility: .visible) {
                Button("Remove", role: .destructive) {
                    store.remove(day)
                    dismiss()
                }
            } message: {
                Text("The day will show as not logged.")
            }
        }
        .onAppear {
            guard !loaded else { return }
            loaded = true
            if let entry = store.entry(day) {
                draft = entry
                exists = true
            }
        }
        .presentationDragIndicator(.visible)
    }

    /// One tap logs the day as dry and closes, keeping any note.
    private func saveDry() {
        draft.counts = [:]
        store.set(draft, for: day)
        dismiss()
    }

    private var summary: some View {
        let level = settings.scale.level(draft.total)
        return HStack(spacing: 16) {
            ZStack {
                Circle().fill(isBlank ? Color.primary.opacity(0.07) : settings.palette.fill(level))
                Text(draft.total, format: .number)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(isBlank ? Color.secondary : settings.palette.onFill(level))
                    .contentTransition(.numericText())
            }
            .frame(width: 84, height: 84)
            VStack(alignment: .leading, spacing: 4) {
                Group {
                    if isBlank {
                        Text("Not logged yet")
                    } else {
                        Text(level.name)
                    }
                }
                .font(.title2.bold())
                Group {
                    if isBlank {
                        Text("Count your drinks, or mark it dry.")
                    } else if level == .dry {
                        Text("Nothing to drink.")
                    } else {
                        Text("Every drink counts as one.")
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .card()
        .animation(.snappy, value: draft.total)
    }
}
