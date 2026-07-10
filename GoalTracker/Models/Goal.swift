import Foundation
import SwiftData

@Model
final class Goal {
    @Attribute(.unique) var id: UUID
    var title: String
    var goalDescription: String
    var startDate: Date
    var targetDate: Date
    
    @Relationship(deleteRule: .cascade, inverse: \Task.goal)
    var tasks: [Task] = []
    
    @Relationship(deleteRule: .cascade, inverse: \TimelineConfiguration.goal)
    var configuration: TimelineConfiguration?
    
    init(
        id: UUID = UUID(),
        title: String,
        goalDescription: String,
        startDate: Date,
        targetDate: Date
    ) {
        self.id = id
        self.title = title
        self.goalDescription = goalDescription
        self.startDate = startDate
        self.targetDate = targetDate
    }
}
