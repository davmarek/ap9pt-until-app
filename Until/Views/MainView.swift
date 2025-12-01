import SwiftUI
import SwiftData

struct MainView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var events: [Event]
    
    @State private var showingAddBirthday = false
    @State private var showingAddNameday = false
    @State private var showingSettings = false
    @State private var filter: EventType? = nil // nil = all
    
    var todayEvents: [Event] {
        sortedEvents.filter { DateUtils.daysUntil(date: $0.date) == 0 }
    }
    
    var upcomingEvents: [Event] {
        sortedEvents.filter { DateUtils.daysUntil(date: $0.date) > 0 }
    }
    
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
                if !todayEvents.isEmpty {
                    Section {
                        ForEach(todayEvents) { event in
                            ZStack {
                                NavigationLink(destination: EventDetailView(event: event)) {
                                    EmptyView()
                                }
                                .opacity(0)
                                
                                TodayEventRowView(event: event)
                            }
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.hidden)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteEvent(event)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    } header: {
                        Text("Today")
                            .font(.headline)
                            .foregroundStyle(.primary)
                    }
                }
                
                Section {
                    ForEach(upcomingEvents) { event in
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
                } header: {
                    if !todayEvents.isEmpty {
                        Text("Upcoming")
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
        NotificationManager.shared.cancelNotification(for: event)
    }
}

#Preview {
    MainView()
        .modelContainer(for: Event.self, inMemory: true)
}
