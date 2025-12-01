import SwiftUI

struct TodayEventRowView: View {
    let event: Event
    
    var body: some View {
        HStack {
            Image(systemName: event.type == .birthday ? "birthday.cake.fill" : "calendar")
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 50, height: 50)
                .background(
                    Circle()
                        .fill(.white.opacity(0.3))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(event.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                
                Text(event.type == .birthday ? "Happy Birthday!" : "Happy Nameday!")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.9))
            }
            
            Spacer()
            
            Text("TODAY")
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .foregroundStyle(event.type == .birthday ? .pink : .blue)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(.white)
                )
        }
        .padding()
        .background(
            LinearGradient(
                colors: event.type == .birthday 
                    ? [.pink, .purple] 
                    : [.blue, .cyan],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        // .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    TodayEventRowView(event: Event(name: "David", date: Date(), type: .birthday))
        .padding()
}
