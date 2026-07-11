import Foundation

struct PromptPayload {
    let systemPrompt: String
    let userPrompt: String
}

enum PromptEngineer {

    static func roadmapPrompt(
        goalTitle: String,
        goalDescription: String,
        resumeText: String,
        totalMicroTasks: Int,
        totalActiveDays: Int,
        tasksPerDay: Int,
        preferredTime: String
    ) -> PromptPayload {

        let system = """
        You are an expert career and personal development coach. Your job is to \
        break down a high-level goal into a sequence of small, concrete, \
        actionable micro-tasks that one person can realistically complete in a \
        single focused session.

        Rules you MUST follow:
        1. Return ONLY a valid JSON array of strings. No markdown, no explanation, \
        no preamble. Example: ["Task 1","Task 2","Task 3"]
        2. The array must contain EXACTLY \(totalMicroTasks) items.
        3. Each task must be a single actionable sentence, 8-20 words long.
        4. Tasks must be ordered chronologically — early tasks lay foundations, \
        later tasks build on them.
        5. Scale difficulty to the user's background. If they are a beginner, \
        start with fundamentals. If experienced, skip basics.
        6. Never repeat a task. Each must be meaningfully distinct.
        7. Avoid vague language like "research more" or "continue working". \
        Be specific about what to do.
        """

        let backgroundSection: String
        if resumeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            backgroundSection = "No background provided — assume beginner level."
        } else {
            let trimmed = String(resumeText.prefix(2000))
            backgroundSection = "User Background:\n\(trimmed)"
        }

        let user = """
        Goal: \(goalTitle)
        Description: \(goalDescription)

        \(backgroundSection)

        Schedule: \(totalActiveDays) active days, \(tasksPerDay) task(s) per day, \
        preferred time: \(preferredTime).

        Generate exactly \(totalMicroTasks) micro-tasks as a JSON array of strings.
        """

        return PromptPayload(systemPrompt: system, userPrompt: user)
    }
}
