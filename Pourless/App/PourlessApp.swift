import SwiftUI
import UIKit
import UserNotifications

@main
struct PourlessApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(LogStore.shared)
                .environment(AppSettings.shared)
                .environment(AppRouter.shared)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                AppServices.refresh()
                LiveTally.shared.resume()
            }
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        ReminderScheduler.shared.registerCategories()
        LogStore.shared.setDeviceBackupAllowed(AppSettings.shared.allowDeviceBackup)
        LogStore.shared.onChange = { AppServices.refresh() }
        #if DEBUG
        DebugLaunch.apply()
        #endif
        return true
    }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }

    // Show the reminder even while the app is open.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }

    // "Log a dry day" works from the notification without opening the app.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let raw = response.notification.request.content.userInfo[ReminderScheduler.dayKey] as? String
        let day = raw.flatMap(DayKey.init(string:)) ?? DayKey(response.notification.date)
        let action = response.actionIdentifier
        DispatchQueue.main.async {
            switch action {
            case ReminderScheduler.logDryAction:
                LogStore.shared.markDryIfNoDrinks(day)
            case ReminderScheduler.logDrinksAction, UNNotificationDefaultActionIdentifier:
                AppRouter.shared.open(day)
            default:
                break
            }
            completionHandler()
        }
    }
}

final class SceneDelegate: NSObject, UIWindowSceneDelegate {
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        if let item = connectionOptions.shortcutItem {
            QuickActions.handle(item)
        }
    }

    func windowScene(_ windowScene: UIWindowScene, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        QuickActions.handle(shortcutItem)
        completionHandler(true)
    }
}
