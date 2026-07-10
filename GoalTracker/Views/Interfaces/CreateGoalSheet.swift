import SwiftUI

struct CreateGoalSheet: View {
    @Environment(\.dismiss) private var dismiss
    let taskStore: TaskStore
    
    @State private var title = ""
    @State private var goalDescription = ""
    @State private var startDate = Date()
    @State private var targetDate = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    
    @State private var daysPerWeek = 5
    @State private var microTasksPerDay = 2
    @State private var preferredTimeOfDay = "morning"
    @State private var resumeText = ""
    
    private let timeOptions = ["morning", "afternoon", "evening"]
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Create New Goal")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color(NSColor.windowBackgroundColor))
            
            Divider()
            
            Form {
                Section {
                    TextField("Title (e.g., Learn macOS Development)", text: $title)
                    TextField("Description (e.g., Build 3 core swift apps)", text: $goalDescription)
                } header: {
                    Text("Goal Details")
                        .font(.headline)
                }
                
                Section {
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                    DatePicker("Target Date", selection: $targetDate, in: startDate..., displayedComponents: .date)
                } header: {
                    Text("Timeline")
                        .font(.headline)
                }
                
                Section {
                    Stepper("Days Per Week: \(daysPerWeek)", value: $daysPerWeek, in: 1...7)
                    Stepper("Micro-Tasks Per Day: \(microTasksPerDay)", value: $microTasksPerDay, in: 1...10)
                    Picker("Preferred Pacing Time", selection: $preferredTimeOfDay) {
                        ForEach(timeOptions, id: \.self) { option in
                            Text(option.capitalized).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Pacing Configuration")
                        .font(.headline)
                }
                
                Section {
                    TextEditor(text: $resumeText)
                        .frame(minHeight: 80)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                        )
                    Text("Paste your resume, experience, or current knowledge level. The roadmap generator will adapt tasks to match your background.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } header: {
                    Text("Starting Point / Background Context")
                        .font(.headline)
                }
            }
            .formStyle(.grouped)
            .padding(.horizontal, 8)
            
            Divider()
            
            HStack(spacing: 12) {
                Spacer()
                MacActionButton(title: "Cancel", isPrimary: false) {
                    dismiss()
                }
                MacActionButton(title: "Create Goal", isPrimary: true) {
                    saveGoal()
                }
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color(NSColor.windowBackgroundColor))
        }
        .frame(width: 500, height: 600)
    }
    
    private func saveGoal() {
        taskStore.createGoal(
            title: title,
            goalDescription: goalDescription,
            startDate: startDate,
            targetDate: targetDate,
            daysPerWeek: daysPerWeek,
            microTasksPerDay: microTasksPerDay,
            preferredTimeOfDay: preferredTimeOfDay
        )
        dismiss()
    }
}
