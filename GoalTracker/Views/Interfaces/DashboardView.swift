import SwiftUI
import SwiftData

struct DashboardView: View {
    let taskStore: TaskStore
    @Binding var selection: SidebarSelection
    @Binding var isShowingCreateSheet: Bool
    @Binding var isShowingShortcutsHelp: Bool
    
    @Query(sort: \Goal.startDate) private var goals: [Goal]
    @Query(sort: \Task.dueDate) private var tasks: [Task]
    
    private var completedTasksCount: Int {
        tasks.filter { $0.isCompleted }.count
    }
    
    private var totalTasksCount: Int {
        tasks.count
    }
    
    private var overallProgress: Double {
        totalTasksCount == 0 ? 0.0 : Double(completedTasksCount) / Double(totalTasksCount)
    }
    
    private var todaysTasks: [Task] {
        let calendar = Calendar.current
        return tasks.filter { calendar.isDateInToday($0.dueDate) }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                // Header Panel
                VStack(alignment: .leading, spacing: 6) {
                    Text("Dashboard")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                    Text(Date(), style: .date)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 8)
                
                // Metrics Overview Grid
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 18), GridItem(.flexible(), spacing: 18), GridItem(.flexible(), spacing: 18)], spacing: 18) {
                    // Active Goals Card
                    dashboardMetricCard(
                        title: "Active Goals",
                        value: "\(goals.count)",
                        subtitle: "Current milestones",
                        icon: "target",
                        gradientColors: [Color.blue.opacity(0.85), Color.purple.opacity(0.85)]
                    )
                    
                    // Tasks Progress Card
                    dashboardMetricCard(
                        title: "Tasks Completed",
                        value: "\(completedTasksCount) / \(totalTasksCount)",
                        subtitle: "\(Int(overallProgress * 100))% overall progress",
                        icon: "checkmark.circle.fill",
                        gradientColors: [Color.emerald, Color.teal.opacity(0.9)]
                    )
                    
                    // Consistency Metric
                    dashboardMetricCard(
                        title: "Daily Tasks Today",
                        value: "\(todaysTasks.filter { $0.isCompleted }.count) / \(todaysTasks.count)",
                        subtitle: todaysTasks.isEmpty ? "All caught up" : "Action items remaining",
                        icon: "flame.fill",
                        gradientColors: [Color.orange.opacity(0.9), Color.red.opacity(0.85)]
                    )
                }
                
                // Main Content Splitting: Focus list on left, Goal progress on right
                HStack(alignment: .top, spacing: 24) {
                    // Today's Focus List
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Today's Focus Tasks")
                                .font(.title2)
                                .fontWeight(.bold)
                            Spacer()
                            if !todaysTasks.isEmpty {
                                Text("\(todaysTasks.filter { !$0.isCompleted }.count) remaining")
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(Color.orange.opacity(0.2)))
                                    .foregroundColor(.orange)
                            }
                        }
                        
                        if todaysTasks.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "checklist.checked")
                                    .font(.system(size: 42))
                                    .foregroundColor(.secondary.opacity(0.6))
                                Text("No tasks scheduled for today")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Text("Select an active goal to build a roadmap or create a new goal.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary.opacity(0.8))
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity, minHeight: 200)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(NSColor.controlBackgroundColor).opacity(0.3))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color(NSColor.separatorColor).opacity(0.25), lineWidth: 1)
                            )
                        } else {
                            VStack(spacing: 10) {
                                ForEach(todaysTasks) { task in
                                    HStack(spacing: 12) {
                                        Button {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                taskStore.toggleTaskCompletion(task)
                                            }
                                        } label: {
                                            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                                .font(.title3)
                                                .foregroundColor(task.isCompleted ? .green : .secondary)
                                        }
                                        .buttonStyle(.plain)
                                        
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(task.title)
                                                .font(.body)
                                                .fontWeight(.medium)
                                                .strikethrough(task.isCompleted)
                                                .foregroundColor(task.isCompleted ? .secondary : .primary)
                                            
                                            if let goalTitle = task.goal?.title {
                                                Text(goalTitle)
                                                    .font(.caption)
                                                    .foregroundColor(.accentColor)
                                            }
                                        }
                                        Spacer()
                                    }
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(Color(NSColor.controlBackgroundColor).opacity(0.5))
                                    )
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Active Goals Overview
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Active Milestones")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        if goals.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "flag.slash.fill")
                                    .font(.system(size: 42))
                                    .foregroundColor(.secondary.opacity(0.6))
                                Text("No Active Goals")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                MacActionButton(title: "Add Your First Goal", iconName: "plus") {
                                    isShowingCreateSheet = true
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: 200)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(NSColor.controlBackgroundColor).opacity(0.3))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color(NSColor.separatorColor).opacity(0.25), lineWidth: 1)
                            )
                        } else {
                            VStack(spacing: 12) {
                                ForEach(goals) { goal in
                                    Button {
                                        selection = .goal(goal.id)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 8) {
                                            HStack {
                                                Text(goal.title)
                                                    .font(.headline)
                                                    .foregroundColor(.primary)
                                                Spacer()
                                                Image(systemName: "chevron.right")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                            
                                            let goalTasks = goal.tasks
                                            let completedCount = goalTasks.filter { $0.isCompleted }.count
                                            let progressVal = goalTasks.isEmpty ? 0.0 : Double(completedCount) / Double(goalTasks.count)
                                            
                                            GoalProgressBar(progress: progressVal)
                                            
                                            HStack {
                                                Text("\(completedCount) / \(goalTasks.count) tasks")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                                Spacer()
                                                Text("\(Int(progressVal * 100))%")
                                                    .font(.caption)
                                                    .fontWeight(.semibold)
                                                    .foregroundColor(.primary)
                                            }
                                        }
                                        .padding(14)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .fill(Color(NSColor.controlBackgroundColor).opacity(0.5))
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .frame(width: 320)
                }
                
                // Quick Actions Panel
                VStack(alignment: .leading, spacing: 14) {
                    Text("Quick Actions")
                        .font(.headline)
                    
                    HStack(spacing: 16) {
                        Button {
                            isShowingCreateSheet = true
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle")
                                Text("New Goal")
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                        }
                        .buttonStyle(.bordered)
                        
                        Button {
                            // Recalibrate all active goals
                            for goal in goals {
                                taskStore.recalibrateRoadmap(for: goal)
                            }
                        } label: {
                            HStack {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                Text("Recalibrate All Schedules")
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                        }
                        .buttonStyle(.bordered)
                        .disabled(goals.isEmpty)
                        
                        Button {
                            isShowingShortcutsHelp = true
                        } label: {
                            HStack {
                                Image(systemName: "keyboard")
                                Text("Shortcuts")
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding(.top, 10)
            }
            .padding(24)
        }
    }
    
    // Custom Dashboard Metric Card
    private func dashboardMetricCard(
        title: String,
        value: String,
        subtitle: String,
        icon: String,
        gradientColors: [Color]
    ) -> some View {
        DashboardCard {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary.opacity(0.85))
                    
                    Text(value)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: gradientColors), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(.white)
                }
            }
            .padding(4)
        }
    }
}

// Add simple extension to support vibrant colors if not already defined
extension Color {
    static var emerald: Color {
        Color(red: 16/255, green: 185/255, blue: 129/255)
    }
}
