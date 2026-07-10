import SwiftUI

struct MacActionButton: View {
    private let title: String
    private let iconName: String?
    private let isPrimary: Bool
    private let action: () -> Void
    
    @State private var isHovering = false
    
    init(
        title: String,
        iconName: String? = nil,
        isPrimary: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.iconName = iconName
        self.isPrimary = isPrimary
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let iconName = iconName {
                    Image(systemName: iconName)
                }
                Text(title)
                    .fontWeight(.medium)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(buttonBackground)
            )
            .foregroundColor(buttonForeground)
            .scaleEffect(isHovering ? 1.02 : 1.0)
            .animation(.easeOut(duration: 0.15), value: isHovering)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovering = hovering
        }
    }
    
    private var buttonBackground: Color {
        if isPrimary {
            return isHovering ? .accentColor.opacity(0.85) : .accentColor
        } else {
            return isHovering ? Color(NSColor.separatorColor).opacity(0.2) : Color(NSColor.controlBackgroundColor)
        }
    }
    
    private var buttonForeground: Color {
        if isPrimary {
            return .white
        } else {
            return .primary
        }
    }
}
