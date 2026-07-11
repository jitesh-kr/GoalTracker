//
//  FullScheduleView.swift
//  GoalTracker
//
//  Created by Jitesh Kumar on 10/07/26.
//

import SwiftUI
import SwiftData

enum SidebarSelection: Hashable {
    case dashboard
    case goal(UUID)
}

struct FullScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var goals: [Goal]
    @Query private var tasks: [Task]
    
    @State private var selection: SidebarSelection = .dashboard
    @State private var isShowingCreateSheet = false
    @State private var isShowingShortcutsHelp = false
    
    private var taskStore: TaskStore {
        TaskStore(modelContext: modelContext)
    }
    
    private var completedTasksCount: Int {
        tasks.filter { $0.isCompleted }.count
    }
    
    private var totalTasksCount: Int {
        tasks.count
    }
    
    private var overallProgress: Double {
        totalTasksCount == 0 ? 0.0 : Double(completedTasksCount) / Double(totalTasksCount)
    }
    
    private var isGoalSelected: Bool {
        if case .goal = selection { return true }
        return false
    }
    
    var body: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Overall Progress")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(Int(overallProgress * 100))% Completed")
                                .font(.headline)
                                .fontWeight(.bold)
                        }
                        Spacer()
                        Image(systemName: "chart.bar.fill")
                            .font(.title2)
                            .foregroundColor(.accentColor)
                    }
                    GoalProgressBar(progress: overallProgress)
                }
                .padding(16)
                .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
                
                Divider()
                
                List(selection: $selection) {
                    NavigationLink(value: SidebarSelection.dashboard) {
                        Label("Dashboard", systemImage: "square.grid.2x2.fill")
                    }
                    .padding(.vertical, 4)
                    
                    Divider()
                    
                    Text("MY GOALS")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                        .padding(.top, 8)
                        .padding(.bottom, 4)
                    
                    ForEach(goals) { goal in
                        NavigationLink(value: SidebarSelection.goal(goal.id)) {
                            HStack {
                                Image(systemName: "target")
                                    .foregroundColor(.accentColor)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(goal.title)
                                        .font(.body)
                                        .fontWeight(.medium)
                                    Text("\(goal.tasks.filter { $0.isCompleted }.count) / \(goal.tasks.count) Tasks")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                deleteGoal(goal)
                            } label: {
                                Label("Delete Goal", systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteGoal(goal)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.sidebar)
                
                Spacer()
                
                Divider()
                
                Button {
                    isShowingCreateSheet = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add New Goal")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .padding(12)
            }
            .navigationSplitViewColumnWidth(min: 220, ideal: 240, max: 300)
        } detail: {
            switch selection {
            case .dashboard:
                DashboardView(
                    taskStore: taskStore,
                    selection: $selection,
                    isShowingCreateSheet: $isShowingCreateSheet,
                    isShowingShortcutsHelp: $isShowingShortcutsHelp
                )
            case .goal(let goalId):
                if let goal = goals.first(where: { $0.id == goalId }) {
                    GoalDetailView(goal: goal, taskStore: taskStore)
                } else {
                    DashboardView(
                        taskStore: taskStore,
                        selection: $selection,
                        isShowingCreateSheet: $isShowingCreateSheet,
                        isShowingShortcutsHelp: $isShowingShortcutsHelp
                    )
                }
            }
        }
        .sheet(isPresented: $isShowingCreateSheet) {
            CreateGoalSheet(taskStore: taskStore)
        }
        .sheet(isPresented: $isShowingShortcutsHelp) {
            ShortcutsHelpView()
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: { isShowingShortcutsHelp = true }) {
                    Label("Keyboard Shortcuts", systemImage: "keyboard")
                }
                .help("Show Keyboard Shortcuts")
            }
        }
        .background {
            Group {
                // Delete Goal Shortcut
                Button("") {
                    if case .goal(let selectedId) = selection,
                       let goalToDelete = goals.first(where: { $0.id == selectedId }) {
                        deleteGoal(goalToDelete)
                    }
                }
                .keyboardShortcut(.delete, modifiers: [.command])
                .disabled(!isGoalSelected)
                
                // New Goal Shortcut
                Button("") {
                    isShowingCreateSheet = true
                }
                .keyboardShortcut("n", modifiers: [.command])
                
                // Go to Dashboard Shortcut
                Button("") {
                    selection = .dashboard
                }
                .keyboardShortcut("d", modifiers: [.command])
                
                // Recalibrate Shortcut
                Button("") {
                    triggerRecalibrate()
                }
                .keyboardShortcut("r", modifiers: [.command])
            }
            .opacity(0)
            .allowsHitTesting(false)
            .frame(width: 0, height: 0)
        }
    }
    
    private func deleteGoal(_ goal: Goal) {
        withAnimation {
            if case .goal(let selectedId) = selection, selectedId == goal.id {
                selection = .dashboard
            }
            taskStore.deleteGoal(goal)
        }
    }
    
    private func triggerRecalibrate() {
        switch selection {
        case .dashboard:
            for goal in goals {
                taskStore.recalibrateRoadmap(for: goal)
            }
        case .goal(let goalId):
            if let goal = goals.first(where: { $0.id == goalId }) {
                taskStore.recalibrateRoadmap(for: goal)
            }
        }
    }
}
