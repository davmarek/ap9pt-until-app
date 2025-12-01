import SwiftUI
import SwiftData

struct AddBirthdayView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var date: Date = Date()
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                    DatePicker("Date", selection: $date, displayedComponents: [.date])
                }
            }
            .navigationTitle("Add Birthday")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        addBirthday()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func addBirthday() {
        let newEvent = Event(name: name, date: date, type: .birthday)
        modelContext.insert(newEvent)
        dismiss()
    }
}
