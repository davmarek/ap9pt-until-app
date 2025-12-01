import Foundation
import UserNotifications

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
    
    func rescheduleAll(events: [Event], birthdayEnabled: Bool, birthdayTime: Date, namedayEnabled: Bool, namedayTime: Date) {
        // First, cancel all existing notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        // If nothing is enabled, we are done
        if !birthdayEnabled && !namedayEnabled { return }
        
        for event in events {
            schedule(event: event, birthdayEnabled: birthdayEnabled, birthdayTime: birthdayTime, namedayEnabled: namedayEnabled, namedayTime: namedayTime)
        }
    }
    
    func schedule(event: Event) {
        let defaults = UserDefaults.standard
        let birthdayEnabled = defaults.bool(forKey: "notificationsBirthday")
        let namedayEnabled = defaults.bool(forKey: "notificationsNameday")
        let birthdayTime = Date(timeIntervalSince1970: defaults.double(forKey: "notificationsBirthdayTime"))
        let namedayTime = Date(timeIntervalSince1970: defaults.double(forKey: "notificationsNamedayTime"))
        
        schedule(event: event, birthdayEnabled: birthdayEnabled, birthdayTime: birthdayTime, namedayEnabled: namedayEnabled, namedayTime: namedayTime)
    }

    func schedule(event: Event, birthdayEnabled: Bool, birthdayTime: Date, namedayEnabled: Bool, namedayTime: Date) {
        if event.type == .birthday && !birthdayEnabled { return }
        if event.type == .nameday && !namedayEnabled { return }
        
        let time = event.type == .birthday ? birthdayTime : namedayTime
        scheduleNotification(for: event, at: time)
    }
    
    private func scheduleNotification(for event: Event, at time: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Until: \(event.name)"
        content.body = "It's \(event.name)'s \(event.type.rawValue) today!"
        content.sound = .default
        
        let calendar = Calendar.current
        let eventComponents = calendar.dateComponents([.month, .day], from: event.date)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: time)
        
        var triggerComponents = DateComponents()
        triggerComponents.month = eventComponents.month
        triggerComponents.day = eventComponents.day
        triggerComponents.hour = timeComponents.hour
        triggerComponents.minute = timeComponents.minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: true)
        
        let request = UNNotificationRequest(identifier: event.id.uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func cancelNotification(for event: Event) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [event.id.uuidString])
    }
}
