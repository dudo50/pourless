import SwiftUI

struct RootView: View {
    @Environment(AppRouter.self) private var router
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.tab) {
            TodayView()
                .tabItem { Label("Today", systemImage: "sun.horizon.fill") }
                .tag(AppTab.today)
            CalendarScreen()
                .tabItem { Label("Calendar", systemImage: "circle.grid.3x3.fill") }
                .tag(AppTab.calendar)
            InsightsView()
                .tabItem { Label("Insights", systemImage: "chart.bar.xaxis") }
                .tag(AppTab.insights)
            SettingsView()
                .tabItem { Label("Settings", systemImage: "slider.horizontal.3") }
                .tag(AppTab.settings)
        }
        .fontDesign(.rounded)
        .environment(\.calendar, .gregorianLocal)
        .sheet(item: $router.editingDay) { day in
            DayLogSheet(day: day)
        }
        .fullScreenCover(isPresented: Binding(
            get: { !settings.hasOnboarded },
            set: { settings.hasOnboarded = !$0 }
        )) {
            WelcomeView()
        }
        .overlay(alignment: .top) {
            if let toast = router.toast {
                ToastView(text: toast.text)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.35), value: router.toast)
    }
}

struct ToastView: View {
    let text: String

    var body: some View {
        Text(verbatim: text)
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(.regularMaterial, in: Capsule())
            .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
            .padding(.top, 6)
    }
}
