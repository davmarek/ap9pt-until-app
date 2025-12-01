import SwiftUI
import SwiftData

struct AddBirthdayView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var date: Date = Date()
    @State private var phoneNumber: String = ""
    @State private var note: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Name", text: $name)
                    DatePicker("Date", selection: $date, displayedComponents: [.date])
                }
                
                Section("Optional") {
                    TextField("Phone Number", text: $phoneNumber)
                        .keyboardType(.phonePad)
                    
                    TextField("Note", text: $note, axis: .vertical)
                        .lineLimit(3...6)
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
        let newEvent = Event(
            name: name,
            date: date,
            type: .birthday,
            phoneNumber: phoneNumber.isEmpty ? nil : phoneNumber,
            note: note.isEmpty ? nil : note
        )

        modelContext.insert(newEvent)
        NotificationManager.shared.schedule(event: newEvent)
        dismiss()
    }
}
