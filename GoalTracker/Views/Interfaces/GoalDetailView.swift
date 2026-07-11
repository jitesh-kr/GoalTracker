import SwiftUI
import SwiftData

struct GoalDetailView: View {
    let goal: Goal
    let taskStore: TaskStore
    
    @Environment(\.modelContext) private var modelContext
    @Environment(LocalAIService.self) private var aiService
    
    @State private var resumeText = ""
    @State private var daysPerWeek = 5
    @State private var microTasksPerDay = 2
    @State private var preferredTime = "morning"
    
    private let timeOptions = ["morning", "afternoon", "evening"]
    
    private var completedTasksCount: Int {
        goal.tasks.filter { $0.isCompleted }.count
    }
    
    private var totalTasksCount: Int {
        goal.tasks.count
    }
    
    private var progress: Double {
        totalTasksCount == 0 ? 0.0 : Double(completedTasksCount) / Double(totalTasksCount)
    }
    
    private var weeks: [(Int, [Task])] {
        let sorted = goal.tasks.sorted(by: { $0.dueDate < $1.dueDate })
        guard !sorted.isEmpty else { return [] }
        
        let calendar = Calendar.current
        var result: [(Int, [Task])] = []
        let start = sorted.first!.dueDate
        
        for task in sorted {
            let days = calendar.dateComponents([.day], from: start, to: task.dueDate).day ?? 0
            let weekNum = (days / 7) + 1
            
            if let index = result.firstIndex(where: { $0.0 == weekNum }) {
                result[index].1.append(task)
            } else {
                result.append((weekNum, [task]))
            }
        }
        
        return result.sorted(by: { $0.0 < $1.0 })
    }
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(goal.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Text(goal.goalDescription)
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                
                HStack(spacing: 20) {
                    Label("\(goal.startDate, style: .date) - \(goal.targetDate, style: .date)", systemImage: "calendar")
                        .foregroundColor(.secondary)
                    
                    Label("\(totalTasksCount) Tasks", systemImage: "checklist")
                        .foregroundColor(.secondary)
                }
                .font(.subheadline)
            }
            .padding(24)
            .background(Color(NSColor.windowBackgroundColor))
            
            Divider()
            
            ScrollView {
                VStack(spacing: 20) {
                    DashboardCard {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Roadmap Progress")
                                    .font(.headline)
                                Text("\(completedTasksCount) of \(totalTasksCount) tasks completed (\(Int(progress * 100))%)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                        GoalProgressBar(progress: progress)
                            .padding(.top, 4)
                    }
                    
                    HStack(alignment: .top, spacing: 20) {
                        VStack(spacing: 20) {
                            DashboardCard {
                                Text("Starting Point / Context")
                                    .font(.headline)
                                TextEditor(text: $resumeText)
                                    .frame(minHeight: 120)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(Color.secondary.opacity(0.15), lineWidth: 1)
                                    )
                                    .font(.body)
                                    .padding(.vertical, 4)
                                Text("Add details about your background or upload a resume. This context shapes task difficulty.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            DashboardCard {
                                Text("Pacing Configuration")
                                    .font(.headline)
                                    .padding(.bottom, 4)
                                
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Text("Days Per Week")
                                        Spacer()
                                        Stepper("\(daysPerWeek)", value: $daysPerWeek, in: 1...7) { _ in
                                            updatePacing()
                                        }
                                    }
                                    
                                    HStack {
                                        Text("Tasks Per Day")
                                        Spacer()
                                        Stepper("\(microTasksPerDay)", value: $microTasksPerDay, in: 1...10) { _ in
                                            updatePacing()
                                        }
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("Preferred Time")
                                            .font(.subheadline)
                                        Picker("Preferred Time", selection: $preferredTime) {
                                            ForEach(timeOptions, id: \.self) { option in
                                                Text(option.capitalized).tag(option)
                                            }
                                        }
                                        .pickerStyle(.segmented)
                                        .onChange(of: preferredTime) { _, _ in
                                            updatePacing()
                                        }
                                    }
                                }
                            }
                            
                            VStack(spacing: 12) {
                                MacActionButton(
                                    title: aiService.generationPhase == .generating || aiService.generationPhase == .loadingModel ? "Generating..." : (totalTasksCount == 0 ? "Generate Roadmap" : "Regenerate Roadmap"),
                                    iconName: "sparkles",
                                    isPrimary: true
                                ) {
                                    _Concurrency.Task {
                                        await taskStore.generateRoadmap(for: goal, resumeText: resumeText, aiService: aiService)
                                    }
                                }
                                .disabled(aiService.generationPhase == .generating || aiService.generationPhase == .loadingModel || aiService.generationPhase == .parsingResponse)
                                .frame(maxWidth: .infinity)
                                
                                if let error = getErrorMessage() {
                                    Text(error)
                                        .font(.caption)
                                        .foregroundColor(.red)
                                        .multilineTextAlignment(.center)
                                }
                                
                                if totalTasksCount > 0 {
                                    MacActionButton(
                                        title: "Recalibrate Schedule",
                                        iconName: "arrow.triangle.2.circlepath",
                                        isPrimary: false
                                    ) {
                                        taskStore.recalibrateRoadmap(for: goal)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                        }
                        .frame(width: 300)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Your Roadmap")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            if goal.tasks.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 40))
                                        .foregroundColor(.accentColor.opacity(0.6))
                                    Text("No Roadmap Generated")
                                        .font(.headline)
                                    Text("Enter your starting point details and click 'Generate Roadmap' to create a customized step-by-step micro-task path.")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal)
                                }
                                .frame(maxWidth: .infinity, minHeight: 300)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(Color(NSColor.controlBackgroundColor).opacity(0.3))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(Color(NSColor.separatorColor).opacity(0.3), lineWidth: 1)
                                )
                            } else {
                                ForEach(weeks, id: \.0) { weekNum, weekTasks in
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text("Week \(weekNum)")
                                            .font(.headline)
                                            .foregroundColor(.accentColor)
                                            .padding(.bottom, 2)
                                        
                                        ForEach(weekTasks) { task in
                                            GoalTaskRow(task: task) {
                                                taskStore.toggleTaskCompletion(task)
                                            }
                                        }
                                    }
                                    .padding(.bottom, 10)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(24)
            }
        }
        .background(Color(NSColor.underPageBackgroundColor))
        .onAppear {
            loadGoalData()
        }
        .onChange(of: goal) { _, _ in
            loadGoalData()
        }
    }
    
    private func loadGoalData() {
        if let config = goal.configuration {
            daysPerWeek = config.daysPerWeek
            microTasksPerDay = config.microTasksPerDay
            preferredTime = config.preferredTimeOfDay
        }
    }
    
    private func updatePacing() {
        taskStore.updateGoalPacing(
            goal: goal,
            daysPerWeek: daysPerWeek,
            microTasksPerDay: microTasksPerDay,
            preferredTimeOfDay: preferredTime
        )
    }
    
    private func getErrorMessage() -> String? {
        if case .failed(let msg) = aiService.generationPhase {
            return msg
        }
        return nil
    }
}
