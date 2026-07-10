import SwiftUI

struct ShortcutsHelpView: View {
    @Environment(\.dismiss) private var dismiss
    
    private let shortcuts = [
        ShortcutItem(action: "Create New Goal", keys: ["⌘", "N"]),
        ShortcutItem(action: "Go to Dashboard", keys: ["⌘", "D"]),
        ShortcutItem(action: "Recalibrate Plan", subtitle: "Recalibrates current goal, or all goals if on Dashboard", keys: ["⌘", "R"]),
        ShortcutItem(action: "Delete Selected Goal", keys: ["⌘", "⌫"]),
        ShortcutItem(action: "Toggle Sidebar", keys: ["⌥", "⌘", "S"]),
        ShortcutItem(action: "Close Window", keys: ["⌘", "W"]),
        ShortcutItem(action: "Quit Application", keys: ["⌘", "Q"])
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Keyboard Shortcuts")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            
            Divider()
            
            // Shortcuts List
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(shortcuts, id: \.action) { item in
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.action)
                                    .font(.body)
                                    .fontWeight(.medium)
                                if let subtitle = item.subtitle {
                                    Text(subtitle)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                ForEach(item.keys, id: \.self) { key in
                                    Text(key)
                                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                                .fill(Color(NSColor.controlBackgroundColor))
                                                .shadow(color: .black.opacity(0.15), radius: 1, x: 0, y: 1)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                                .stroke(Color.secondary.opacity(0.15), lineWidth: 1)
                                        )
                                }
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(NSColor.windowBackgroundColor).opacity(0.3))
                        )
                    }
                }
                .padding(20)
            }
            .frame(maxHeight: 380)
            
            Divider()
            
            // Footer
            HStack {
                Spacer()
                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
        .frame(width: 440)
        .background(Color(NSColor.windowBackgroundColor))
    }
}

private struct ShortcutItem {
    let action: String
    var subtitle: String? = nil
    let keys: [String]
}

#Preview {
    ShortcutsHelpView()
}
