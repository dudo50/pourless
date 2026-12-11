import SwiftUI
import UIKit

/// Builds a recap image of a month or a year and lets the user share or save it.
struct ExportView: View {
    @Environment(LogStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(AppRouter.self) private var router
    @Environment(\.dismiss) private var dismiss

    @State private var isYear: Bool
    @State private var month: MonthKey
    @State private var year: Int
    @State private var dark = false
    @State private var showStats = true
    @State private var image: UIImage?
    @State private var message: String?
    @State private var saver = PhotoSaver()

    init(startWithYear: Bool, month: MonthKey, year: Int) {
        _isYear = State(initialValue: startWithYear)
        _month = State(initialValue: month)
        _year = State(initialValue: year)
    }

    private struct Config: Hashable {
        var isYear: Bool
        var month: MonthKey
        var year: Int
        var dark: Bool
        var showStats: Bool
        var palette: Palette
        var scale: LevelScale
        var firstWeekday: Int
        var entryCount: Int
    }

    private var config: Config {
        Config(
            isYear: isYear, month: month, year: year, dark: dark, showStats: showStats,
            palette: settings.palette, scale: settings.scale, firstWeekday: settings.firstWeekday,
            entryCount: store.entries.count
        )
    }

    private var title: String {
        isYear ? String(year) : Fmt.monthTitle(month)
    }

    var body: some View {
        let today = router.today
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Picker("Period", selection: $isYear) {
                        Text("Month").tag(false)
                        Text("Year").tag(true)
                    }
                    .pickerStyle(.segmented)

                    PeriodHeader(
                        title: title,
                        canGoBack: true,
                        canGoForward: isYear ? year < today.year : month < today.monthKey,
                        back: { if isYear { year -= 1 } else { month = month.previous } },
                        forward: { if isYear { year += 1 } else { month = month.next } }
                    )

                    Group {
                        if let image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .shadow(color: .black.opacity(0.15), radius: 16, y: 6)
                        } else {
                            ProgressView().frame(height: 300)
                        }
                    }
                    .frame(maxWidth: 340, maxHeight: 520)

                    VStack(spacing: 0) {
                        Toggle("Dark background", isOn: $dark)
                            .padding(.vertical, 6)
                        Divider()
                        Toggle("Show totals", isOn: $showStats)
                            .padding(.vertical, 6)
                    }
                    .card(padding: 14)

                    if let image {
                        ShareLink(
                            item: Image(uiImage: image),
                            preview: SharePreview(Text(verbatim: "Pourless · \(title)"), image: Image(uiImage: image))
                        ) {
                            Label("Share image", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(PillButtonStyle(background: Theme.accent))

                        Button {
                            saver.save(image) { ok in
                                message = ok
                                    ? String(localized: "Saved to Photos")
                                    : String(localized: "Couldn't save. Allow Pourless to add photos in iOS Settings.")
                            }
                        } label: {
                            Label("Save to Photos", systemImage: "photo.badge.plus")
                        }
                        .buttonStyle(PillButtonStyle(background: Color.primary.opacity(0.08), foreground: .primary))
                    }

                    Text("The image is made on your iPhone. Nothing is uploaded.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(16)
                .contentColumn(maxWidth: Layout.readableWidth)
            }
            .background(Theme.background)
            .navigationTitle("Share your progress")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .overlay(alignment: .top) {
                if let message {
                    ToastView(text: message)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .task {
                            try? await Task.sleep(for: .seconds(2.4))
                            self.message = nil
                        }
                }
            }
            .animation(.spring(duration: 0.35), value: message)
            .task(id: config) { render(today: today) }
        }
    }

    @MainActor
    private func render(today: DayKey) {
        let card = RecapCard(
            period: isYear ? .year(year) : .month(month),
            entries: store.entries,
            palette: settings.palette,
            scale: settings.scale,
            firstWeekday: settings.firstWeekday,
            today: today,
            dark: dark,
            showStats: showStats
        )
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        image = renderer.uiImage
    }
}

/// Saves an image to the photo library (add-only permission).
final class PhotoSaver: NSObject {
    private var completion: ((Bool) -> Void)?

    func save(_ image: UIImage, completion: @escaping (Bool) -> Void) {
        self.completion = completion
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        let ok = error == nil
        DispatchQueue.main.async {
            self.completion?(ok)
            self.completion = nil
        }
    }
}
