import SwiftUI
import SwiftData

struct EventDetailView: View {
    @Bindable var event: Event
    @Environment(\.dismiss) private var dismiss
    
    var daysRemaining: Int {
        DateUtils.daysUntil(date: event.date)
    }
    
    var body: some View {
        Form {
            Section {
                HStack {
                    Spacer()
                    VStack(spacing: 10) {
                        Image(systemName: event.type == .birthday ? "birthday.cake.fill" : "calendar")
                            .font(.system(size: 60))
                            .foregroundStyle(event.type == .birthday ? .pink : .blue)
                        
                        Text(event.name)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("\(daysRemaining) days until")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        
                        Text(event.date.formatted(.dateTime.day().month().year()))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .listRowBackground(Color.clear)
            }
            
            if event.type == .birthday {
                Section("Contact") {
                    TextField("Phone Number", text: Binding(
                        get: { event.phoneNumber ?? "" },
                        set: { event.phoneNumber = $0.isEmpty ? nil : $0 }
                    ))
                    .keyboardType(.phonePad)
                }
            }
            
            Section("Notes") {
                TextField("Note", text: Binding(
                    get: { event.note ?? "" },
                    set: { event.note = $0.isEmpty ? nil : $0 }
                ), axis: .vertical)
                .lineLimit(3...10)
            }
            
            Section("Settings") {
                Toggle("Notifications", isOn: $event.notificationEnabled)
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
