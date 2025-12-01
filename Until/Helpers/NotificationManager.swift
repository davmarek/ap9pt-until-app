import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
    
    func scheduleNotification(for event: Event) {
        guard event.notificationEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Until: \(event.name)"
        content.body = "It's \(event.name)'s \(event.type.rawValue) today!"
        content.sound = .default
        
        // Calculate trigger date (simplified for now, would need proper year handling)
        let calendar = Calendar.current
        let components = calendar.dateComponents([.month, .day], from: event.date)
        
        // Trigger at 9 AM
        var triggerComponents = components
        triggerComponents.hour = 9
        triggerComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: true)
        
        let request = UNNotificationRequest(identifier: event.id.uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func cancelNotification(for event: Event) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [event.id.uuidString])
    }
}
