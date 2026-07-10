import Foundation
import SwiftData

@Model
final class TimelineConfiguration {
    @Attribute(.unique) var id: UUID
    var daysPerWeek: Int
    var microTasksPerDay: Int
    var preferredTimeOfDay: String
    
    var goal: Goal?
    
    init(
        id: UUID = UUID(),
        daysPerWeek: Int = 5,
        microTasksPerDay: Int = 2,
        preferredTimeOfDay: String = "morning",
        goal: Goal? = nil
    ) {
        self.id = id
        self.daysPerWeek = daysPerWeek
        self.microTasksPerDay = microTasksPerDay
        self.preferredTimeOfDay = preferredTimeOfDay
        self.goal = goal
    }
}
