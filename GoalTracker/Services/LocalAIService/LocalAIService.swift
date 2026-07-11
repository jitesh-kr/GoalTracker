import Foundation
import MLXLMCommon
import Observation

enum GenerationPhase: Sendable, Equatable {
    case idle
    case loadingModel
    case generating
    case parsingResponse
    case complete
    case failed(String)
}

@Observable
final class LocalAIService {

    private(set) var generationPhase: GenerationPhase = .idle
    private let modelManager = ModelManager()

    var modelPhase: ModelLifecyclePhase { modelManager.phase }

    func generateRoadmapTasks(
        goalTitle: String,
        goalDescription: String,
        resumeText: String,
        totalActiveDays: Int,
        tasksPerDay: Int,
        preferredTime: String
    ) async throws -> [String] {

        let totalMicroTasks = totalActiveDays * tasksPerDay
        guard totalMicroTasks > 0 else { return [] }

        defer { teardown() }

        // 1 — Build prompt
        let payload = PromptEngineer.roadmapPrompt(
            goalTitle: goalTitle,
            goalDescription: goalDescription,
            resumeText: resumeText,
            totalMicroTasks: totalMicroTasks,
            totalActiveDays: totalActiveDays,
            tasksPerDay: tasksPerDay,
            preferredTime: preferredTime
        )

        // 2 — Load model
        generationPhase = .loadingModel
        try await modelManager.loadModel()

        // 3 — Run inference
        generationPhase = .generating
        let rawResponse = try await runInference(
            systemPrompt: payload.systemPrompt,
            userPrompt: payload.userPrompt
        )

        // 4 — Parse response
        generationPhase = .parsingResponse
        let tasks = ResponseParser.extractTasks(
            from: rawResponse,
            expectedCount: totalMicroTasks
        )

        guard !tasks.isEmpty else {
            generationPhase = .failed("No tasks could be extracted from the model response.")
            throw LocalAIError.responseParsingFailed
        }

        generationPhase = .complete
        return tasks
    }

    func cancel() {
        teardown()
    }

    // MARK: - Inference

    private func runInference(
        systemPrompt: String,
        userPrompt: String
    ) async throws -> String {
        try await modelManager.withContainer { container in
            let session = ChatSession(container)
            session.instructions = systemPrompt
            session.generateParameters = GenerateParameters(
                temperature: 0.6,
                topP: 0.9,
                repetitionPenalty: 1.1
            )

            let response = try await session.respond(to: userPrompt)
            return response
        }
    }

    // MARK: - Teardown

    private func teardown() {
        modelManager.unloadModel()
        if case .failed = generationPhase { return }
        generationPhase = .idle
    }
}

// MARK: - Response Parsing

private enum ResponseParser {

    static func extractTasks(from raw: String, expectedCount: Int) -> [String] {
        if let jsonTasks = parseJSONArray(from: raw) {
            return clampToExpected(jsonTasks, count: expectedCount)
        }

        if let fenced = extractFencedJSON(from: raw),
           let jsonTasks = parseJSONArray(from: fenced) {
            return clampToExpected(jsonTasks, count: expectedCount)
        }

        return clampToExpected(splitByLines(raw), count: expectedCount)
    }

    private static func parseJSONArray(from text: String) -> [String]? {
        guard let openBracket = text.firstIndex(of: "["),
              let closeBracket = text.lastIndex(of: "]") else {
            return nil
        }

        let jsonSlice = text[openBracket...closeBracket]
        guard let data = String(jsonSlice).data(using: .utf8),
              let array = try? JSONSerialization.jsonObject(with: data) as? [Any] else {
            return nil
        }

        let strings = array.compactMap { element -> String? in
            if let s = element as? String {
                return s.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            return nil
        }

        return strings.isEmpty ? nil : strings
    }

    private static func extractFencedJSON(from text: String) -> String? {
        let patterns = ["```json", "```JSON", "```"]
        for pattern in patterns {
            guard let startRange = text.range(of: pattern) else { continue }
            let afterFence = text[startRange.upperBound...]
            guard let endRange = afterFence.range(of: "```") else { continue }
            let content = String(afterFence[..<endRange.lowerBound])
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !content.isEmpty { return content }
        }
        return nil
    }

    private static func splitByLines(_ text: String) -> [String] {
        text.components(separatedBy: .newlines)
            .map { line in
                var cleaned = line.trimmingCharacters(in: .whitespacesAndNewlines)
                // Strip common list prefixes: "1. ", "- ", "* ", "1) "
                if let dotRange = cleaned.range(of: #"^\d+[\.\)]\s*"#, options: .regularExpression) {
                    cleaned = String(cleaned[dotRange.upperBound...])
                } else if cleaned.hasPrefix("- ") || cleaned.hasPrefix("* ") {
                    cleaned = String(cleaned.dropFirst(2))
                }
                return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter { !$0.isEmpty && $0.count > 3 }
    }

    private static func clampToExpected(_ tasks: [String], count: Int) -> [String] {
        if tasks.count >= count {
            return Array(tasks.prefix(count))
        }
        return tasks
    }
}
