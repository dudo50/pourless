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

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summary

                    Button {
                        withAnimation(.snappy) { draft.counts = [:] }
                    } label: {
                        Label("No drinks — dry day", systemImage: draft.isDry ? "checkmark.circle.fill" : "drop")
                    }
                    .buttonStyle(PillButtonStyle(
                        background: draft.isDry ? settings.palette.fill(.dry) : Color.primary.opacity(0.07),
                        foreground: draft.isDry ? settings.palette.onFill(.dry) : .primary
                    ))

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

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Note").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                        TextField("How did it go? (optional)", text: $draft.note, axis: .vertical)
                            .lineLimit(2...6)
                    }
                    .card(padding: 14)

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
            }
            .background(Theme.background)
            .navigationTitle(Text(verbatim: Fmt.longDay(day)))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.set(draft, for: day)
                        dismiss()
                    }
                    .fontWeight(.bold)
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

    private var summary: some View {
        let level = settings.scale.level(draft.total)
        return HStack(spacing: 16) {
            ZStack {
                Circle().fill(settings.palette.fill(level))
                Text(draft.total, format: .number)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(settings.palette.onFill(level))
                    .contentTransition(.numericText())
            }
            .frame(width: 84, height: 84)
            VStack(alignment: .leading, spacing: 4) {
                Text(level.name).font(.title2.bold())
                Group {
                    if level == .dry {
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
