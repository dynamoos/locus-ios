import UserNotifications

/// Shows the pairing code as a notification while the user is in Settings.
enum PairingCodeNotifier {
    static func requestPermission() {
        Task { _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) }
    }

    static func show(_ code: String) {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "setup.notification.title")
        content.body = String(localized: "setup.notification.body \(code)")
        content.sound = .default
        let request = UNNotificationRequest(identifier: "locus.pairing.code", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
