import Foundation
import SwiftData
import Observation

@Observable
final class TaskStore {
    var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func createGoal(
        title: String,
        goalDescription: String,
        startDate: Date,
        targetDate: Date,
        daysPerWeek: Int,
        microTasksPerDay: Int,
        preferredTimeOfDay: String
    ) {
        let goal = Goal(
            title: title,
            goalDescription: goalDescription,
            startDate: startDate,
            targetDate: targetDate
        )
        let config = TimelineConfiguration(
            daysPerWeek: daysPerWeek,
            microTasksPerDay: microTasksPerDay,
            preferredTimeOfDay: preferredTimeOfDay,
            goal: goal
        )
        goal.configuration = config
        modelContext.insert(goal)
        saveContext()
    }
    
    func deleteGoal(_ goal: Goal) {
        modelContext.delete(goal)
        saveContext()
    }
    
    func toggleTaskCompletion(_ task: Task) {
        task.isCompleted.toggle()
        saveContext()
    }
    
    func updateGoalPacing(goal: Goal, daysPerWeek: Int, microTasksPerDay: Int, preferredTimeOfDay: String) {
        if let config = goal.configuration {
            config.daysPerWeek = daysPerWeek
            config.microTasksPerDay = microTasksPerDay
            config.preferredTimeOfDay = preferredTimeOfDay
        } else {
            let config = TimelineConfiguration(
                daysPerWeek: daysPerWeek,
                microTasksPerDay: microTasksPerDay,
                preferredTimeOfDay: preferredTimeOfDay,
                goal: goal
            )
            goal.configuration = config
        }
        saveContext()
    }
    
    @MainActor
    func generateRoadmap(for goal: Goal, resumeText: String, aiService: LocalAIService) async {
        // Clear existing tasks
        for task in goal.tasks {
            modelContext.delete(task)
        }
        goal.tasks.removeAll()
        
        let config = goal.configuration ?? TimelineConfiguration(goal: goal)
        let calendar = Calendar.current
        
        let start = calendar.startOfDay(for: goal.startDate)
        let end = calendar.startOfDay(for: goal.targetDate)
        
        guard let daysCount = calendar.dateComponents([.day], from: start, to: end).day, daysCount >= 0 else { return }
        
        // Calculate total active days (excluding weekends if daysPerWeek < 6)
        var totalActiveDays = 0
        var currentDayOffset = 0
        while currentDayOffset <= daysCount {
            if let currentDate = calendar.date(byAdding: .day, value: currentDayOffset, to: start) {
                let weekday = calendar.component(.weekday, from: currentDate)
                let isWeekend = (weekday == 1 || weekday == 7)
                if !(config.daysPerWeek < 6 && isWeekend) {
                    totalActiveDays += 1
                }
            }
            currentDayOffset += 1
        }
        
        guard totalActiveDays > 0 else { return }
        
        do {
            let aiTasks = try await aiService.generateRoadmapTasks(
                goalTitle: goal.title,
                goalDescription: goal.goalDescription,
                resumeText: resumeText,
                totalActiveDays: totalActiveDays,
                tasksPerDay: config.microTasksPerDay,
                preferredTime: config.preferredTimeOfDay
            )
            
            // Apply generated tasks to the schedule
            var taskIndex = 0
            currentDayOffset = 0
            
            while currentDayOffset <= daysCount && taskIndex < aiTasks.count {
                guard let currentDate = calendar.date(byAdding: .day, value: currentDayOffset, to: start) else { break }
                let weekday = calendar.component(.weekday, from: currentDate)
                let isWeekend = (weekday == 1 || weekday == 7)
                
                if config.daysPerWeek < 6 && isWeekend {
                    currentDayOffset += 1
                    continue
                }
                
                for _ in 0..<config.microTasksPerDay {
                    if taskIndex < aiTasks.count {
                        let task = Task(
                            title: aiTasks[taskIndex],
                            dueDate: currentDate,
                            isCompleted: false,
                            goal: goal
                        )
                        modelContext.insert(task)
                        goal.tasks.append(task)
                        taskIndex += 1
                    }
                }
                currentDayOffset += 1
            }
            
            saveContext()
        } catch {
            print("Failed to generate roadmap: \(error)")
        }
    }
    
    func recalibrateRoadmap(for goal: Goal) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Find overdue tasks (not completed and due before today)
        let pastUnfinishedTasks = goal.tasks.filter { !$0.isCompleted && calendar.startOfDay(for: $0.dueDate) < today }
        if pastUnfinishedTasks.isEmpty { return }
        
        let remainingTaskCount = pastUnfinishedTasks.count
        
        // Delete missed tasks
        for task in pastUnfinishedTasks {
            if let idx = goal.tasks.firstIndex(of: task) {
                goal.tasks.remove(at: idx)
            }
            modelContext.delete(task)
        }
        
        let futureStartDate = today
        let targetDate = calendar.startOfDay(for: goal.targetDate)
        
        guard targetDate >= futureStartDate else {
            saveContext()
            return
        }
        
        guard let futureDaysCount = calendar.dateComponents([.day], from: futureStartDate, to: targetDate).day, futureDaysCount >= 0 else {
            saveContext()
            return
        }
        
        let config = goal.configuration ?? TimelineConfiguration(goal: goal)
        var futureDates: [Date] = []
        var offset = 0
        
        while offset <= futureDaysCount {
            if let nextDate = calendar.date(byAdding: .day, value: offset, to: futureStartDate) {
                let weekday = calendar.component(.weekday, from: nextDate)
                let isWeekend = (weekday == 1 || weekday == 7)
                if !(config.daysPerWeek < 6 && isWeekend) {
                    futureDates.append(nextDate)
                }
            }
            offset += 1
        }
        
        if futureDates.isEmpty {
            saveContext()
            return
        }
        
        // Re-distribute the missed tasks evenly across the remaining schedule
        var addedCount = 0
        var dateIndex = 0
        let timePrefix = config.preferredTimeOfDay.capitalized
        
        while addedCount < remainingTaskCount {
            let targetDateForTask = futureDates[dateIndex]
            let taskIndex = goal.tasks.count + 1
            let task = Task(
                title: "\(timePrefix): Silent recalibration step (\(taskIndex))",
                dueDate: targetDateForTask,
                isCompleted: false,
                goal: goal
            )
            modelContext.insert(task)
            goal.tasks.append(task)
            
            addedCount += 1
            dateIndex = (dateIndex + 1) % futureDates.count
        }
        
        saveContext()
    }
    
    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            print("Failed to save ModelContext: \(error)")
        }
    }
}
