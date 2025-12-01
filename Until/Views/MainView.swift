import SwiftUI
import SwiftData

struct MainView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var events: [Event]
    
    @State private var showingAddBirthday = false
    @State private var showingAddNameday = false
    @State private var showingSettings = false
    @State private var filter: EventType? = nil // nil = all
    
    var sortedEvents: [Event] {
        let filtered = events.filter { event in
            if let filter = filter {
                return event.type == filter
            }
            return true
        }
        
        return filtered.sorted {
            DateUtils.daysUntil(date: $0.date) < DateUtils.daysUntil(date: $1.date)
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(sortedEvents) { event in
                    NavigationLink(destination: EventDetailView(event: event)) {
                        EventRowView(event: event)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            deleteEvent(event)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle("Until")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: { showingSettings = true }) {
                        Label("Settings", systemImage: "gear")
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    HStack {
                        Menu {
                            Picker("Filter", selection: $filter) {
                                Text("All").tag(Optional<EventType>.none)
                                Text("Birthdays").tag(Optional<EventType>.some(.birthday))
                                Text("Namedays").tag(Optional<EventType>.some(.nameday))
                            }
                        } label: {
                            Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                        }
                        
                        Menu {
                            Button(action: { showingAddBirthday = true }) {
                                Label("Add Birthday", systemImage: "birthday.cake")
                            }
                            Button(action: { showingAddNameday = true }) {
                                Label("Add Nameday", systemImage: "calendar")
                            }
                        } label: {
                            Label("Add Event", systemImage: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingAddBirthday) {
                AddBirthdayView()
            }
            .sheet(isPresented: $showingAddNameday) {
                AddNamedayView()
            }
        }
    }
    
    private func deleteEvent(_ event: Event) {
        modelContext.delete(event)
    }
}

#Preview {
    MainView()
        .modelContainer(for: Event.self, inMemory: true)
}
