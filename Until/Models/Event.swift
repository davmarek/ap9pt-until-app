import Foundation
import SwiftData

@Model
final class Event {
    var id: UUID
    var name: String
    var date: Date
    var type: EventType
    var notificationEnabled: Bool
    
    init(id: UUID = UUID(), name: String, date: Date, type: EventType, notificationEnabled: Bool = true) {
        self.id = id
        self.name = name
        self.date = date
        self.type = type
        self.notificationEnabled = notificationEnabled
    }
}

enum EventType: String, Codable {
    case birthday
    case nameday
}
