import SwiftUI

struct EventRowView: View {
    let event: Event
    
    var daysRemaining: Int {
        DateUtils.daysUntil(date: event.date)
    }
    
    var body: some View {
        HStack {
            Image(systemName: event.type == .birthday ? "birthday.cake.fill" : "calendar")
                .font(.title2)
                .foregroundStyle(event.type == .birthday ? .pink : .blue)
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading) {
                Text(event.name)
                    .font(.headline)
                
                Text(event.date.formatted(.dateTime.day().month()))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text("\(daysRemaining)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                Text("days")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
