import SwiftUI
import SwiftData

struct AddNamedayView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var searchText = ""
    @State private var namedays: [Nameday] = []
    
    @Query private var events: [Event]
    
    var filteredNamedays: [Nameday] {
        if searchText.isEmpty {
            return namedays
        } else {
            return namedays.filter { nameday in
                nameday.names.contains { name in
                    name.localizedCaseInsensitiveContains(searchText)
                }
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            List(filteredNamedays) { nameday in
                let isAdded = events.contains { event in
                    event.type == .nameday && event.name == nameday.names.joined(separator: ", ")
                }
                
                Button(action: {
                    if !isAdded {
                        addNameday(nameday)
                    }
                }) {
                    HStack {
                        Text(nameday.names.joined(separator: ", "))
                            .font(.headline)
                            .foregroundStyle(isAdded ? .secondary : .primary)
                        
                        Spacer()
                        
                        if isAdded {
                            Text("Added")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            Text(formattedDate(for: nameday.date))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .disabled(isAdded)
                .foregroundStyle(.primary)
            }
            .navigationTitle("Add Nameday")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search name")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear(perform: loadNamedays)
        }
    }
    
    private func loadNamedays() {
        guard let url = Bundle.main.url(forResource: "namedays", withExtension: "json") else {
            print("JSON file not found")
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            namedays = try JSONDecoder().decode([Nameday].self, from: data)
        } catch {
            print("Failed to decode JSON: \(error)")
        }
    }
    
    private func addNameday(_ nameday: Nameday) {
        // Convert "MM-dd" to next occurrence Date
        guard let date = DateUtils.dateFrom(monthDayString: nameday.date) else { return }
        
        let names = nameday.names.joined(separator: ", ")
        let newEvent = Event(name: names, date: date, type: .nameday)
        modelContext.insert(newEvent)
        NotificationManager.shared.schedule(event: newEvent)
        dismiss()
    }
    
    private func formattedDate(for dateString: String) -> String {
        guard let date = DateUtils.dateFrom(monthDayString: dateString) else { return dateString }
        return date.formatted(.dateTime.day().month())
    }
}
