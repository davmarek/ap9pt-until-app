import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var events: [Event]
    
    @AppStorage("appTheme") private var appTheme: AppTheme = .system
    @AppStorage("notificationsBirthday") private var notificationsBirthday: Bool = true
    @AppStorage("notificationsNameday") private var notificationsNameday: Bool = true
    @AppStorage("notificationsBirthdayTime") private var notificationsBirthdayTime: Double = 32400 // 9:00 AM
    @AppStorage("notificationsNamedayTime") private var notificationsNamedayTime: Double = 32400 // 9:00 AM
    
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $appTheme) {
                        ForEach(AppTheme.allCases) { theme in
                            Text(theme.displayName).tag(theme)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Notifications") {
                    Toggle("Birthdays", isOn: $notificationsBirthday)
                    if notificationsBirthday {
                        DatePicker("Time", selection: Binding(
                            get: { Date(timeIntervalSince1970: notificationsBirthdayTime) },
                            set: { notificationsBirthdayTime = $0.timeIntervalSince1970 }
                        ), displayedComponents: .hourAndMinute)
                    }
                    
                    Toggle("Namedays", isOn: $notificationsNameday)
                    if notificationsNameday {
                        DatePicker("Time", selection: Binding(
                            get: { Date(timeIntervalSince1970: notificationsNamedayTime) },
                            set: { notificationsNamedayTime = $0.timeIntervalSince1970 }
                        ), displayedComponents: .hourAndMinute)
                    }
                }
                .onChange(of: notificationsBirthday) { rescheduleNotifications() }
                .onChange(of: notificationsNameday) { rescheduleNotifications() }
                .onChange(of: notificationsBirthdayTime) { rescheduleNotifications() }
                .onChange(of: notificationsNamedayTime) { rescheduleNotifications() }
                
                Section("Data") {
                    Button("Delete All Events", role: .destructive) {
                        showingDeleteConfirmation = true
                    }
                }
                
                Section {
                    Text("Until App v1.0")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .listRowBackground(Color.clear)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Delete All Events?", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteAllEvents()
                }
            } message: {
                Text("This action cannot be undone. All your saved birthdays and namedays will be permanently removed.")
            }
        }
        .preferredColorScheme(appTheme == .light ? .light : (appTheme == .dark ? .dark : nil))
    }
    
    private func deleteAllEvents() {
        for event in events {
            modelContext.delete(event)
        }
        // Also cancel notifications (rescheduling with empty list will clear all)
        rescheduleNotifications()
    }
    
    private func rescheduleNotifications() {
        NotificationManager.shared.rescheduleAll(
            events: events,
            birthdayEnabled: notificationsBirthday,
            birthdayTime: Date(timeIntervalSince1970: notificationsBirthdayTime),
            namedayEnabled: notificationsNameday,
            namedayTime: Date(timeIntervalSince1970: notificationsNamedayTime)
        )
    }
}

#Preview {
    SettingsView()
}
