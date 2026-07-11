import SwiftUI
import SwiftData

struct MenuBarTaskView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openWindow) private var openWindow
    @Query(sort: \Task.dueDate) private var tasks: [Task]
    
    private var todaysTasks: [Task] {
        let calendar = Calendar.current
        return tasks.filter { calendar.isDateInToday($0.dueDate) }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Today's Tasks")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                Text(Date(), style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.bottom, 4)
            
            if todaysTasks.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle")
                        .font(.largeTitle)
                        .foregroundColor(.green)
                    Text("All caught up!")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text("No tasks scheduled for today.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(todaysTasks) { task in
                            HStack(alignment: .center, spacing: 10) {
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                                        task.isCompleted.toggle()
                                        try? modelContext.save()
                                    }
                                } label: {
                                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(task.isCompleted ? .green : .secondary)
                                        .font(.title3)
                                }
                                .buttonStyle(.plain)
                                
                                Text(task.title)
                                    .font(.body)
                                    .strikethrough(task.isCompleted)
                                    .foregroundColor(task.isCompleted ? .secondary : .primary)
                                
                                Spacer()
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color(NSColor.windowBackgroundColor))
                            )
                        }
                    }
                }
            }
            
            Divider()
            
            HStack {
                Button {
                    openWindow(id: "main-dashboard")
                } label: {
                    Label("Open Dashboard", systemImage: "macwindow")
                }
                .buttonStyle(.borderless)
                
                Spacer()
                
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.borderless)
                .foregroundColor(.red)
            }
        }
        .padding(16)
        .frame(width: 300, height: 280)
    }
}

#Preview {
    MenuBarTaskView()
        .modelContainer(for: Task.self, inMemory: true)
}
