import Foundation

struct DateUtils {
    static func daysUntil(date: Date) -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Extract month and day from the event date
        let eventComponents = calendar.dateComponents([.month, .day], from: date)
        
        // Find the next occurrence of this month/day
        guard let nextDate = nextOccurrence(of: eventComponents) else { return 0 }
        
        let components = calendar.dateComponents([.day], from: today, to: nextDate)
        return components.day ?? 0
    }
    
    static func nextOccurrence(of dateComponents: DateComponents) -> Date? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let currentYear = calendar.component(.year, from: today)
        
        var nextComponents = dateComponents
        nextComponents.year = currentYear
        
        guard let nextDate = calendar.date(from: nextComponents) else { return nil }
        
        if nextDate < today {
            nextComponents.year = currentYear + 1
            return calendar.date(from: nextComponents)
        }
        
        return nextDate
    }
    
    static func dateFrom(monthDayString: String) -> Date? {
        // Format "MM-dd"
        let components = monthDayString.split(separator: "-")
        guard components.count == 2,
              let month = Int(components[0]),
              let day = Int(components[1]) else { return nil }
        
        let dateComponents = DateComponents(month: month, day: day)
        return nextOccurrence(of: dateComponents)
    }
}
