import Foundation
import MLX
import MLXLMCommon
import MLXLLM
import MLXHuggingFace
import HuggingFace
import Tokenizers
import Observation

enum ModelLifecyclePhase: Sendable, Equatable {
    case idle
    case downloading(progress: Double)
    case loading
    case ready
    case failed(String)
}

@Observable
final class ModelManager {

    private(set) var phase: ModelLifecyclePhase = .idle
    private var container: ModelContainer?

    nonisolated(unsafe) private static let defaultModelID = "mlx-community/Qwen3-4B-4bit"

    var isReady: Bool { phase == .ready }

    func loadModel(id: String = defaultModelID) async throws {
        guard container == nil else { return }
        phase = .loading

        do {
            let configuration = ModelConfiguration(id: id)

            let loaded = try await loadModelContainer(
                from: HubBridge(),
                using: TransformersLoader(),
                configuration: configuration
            )

            container = loaded
            phase = .ready
        } catch {
            phase = .failed(error.localizedDescription)
            throw error
        }
    }

    func withContainer<R: Sendable>(
        _ operation: @Sendable (ModelContainer) async throws -> R
    ) async throws -> R {
        guard let container else {
            throw LocalAIError.modelNotLoaded
        }
        return try await operation(container)
    }

    func unloadModel() {
        container = nil

        MLX.Memory.cacheLimit = 0
        MLX.Memory.clearCache()

        phase = .idle
    }
}

enum LocalAIError: LocalizedError {
    case modelNotLoaded
    case generationFailed(String)
    case responseParsingFailed

    var errorDescription: String? {
        switch self {
        case .modelNotLoaded:
            "The local AI model is not loaded. Please try generating again."
        case .generationFailed(let detail):
            "Generation failed: \(detail)"
        case .responseParsingFailed:
            "Could not parse the AI response into tasks. Please try again."
        }
    }
}

// MARK: - Manual MLX/HuggingFace Bridges (Macro Replacement)
// These structs replace the #huggingFaceLoadModelContainer macro which fails
// due to a known Swift macro namespace resolution bug with the HuggingFace module.

private struct HubBridge: MLXLMCommon.Downloader {
    private let upstream: HubClient

    init(_ upstream: HubClient = HubClient()) {
        self.upstream = upstream
    }

    public func download(
        id: String,
        revision: String?,
        matching patterns: [String],
        useLatest: Bool,
        progressHandler: @Sendable @escaping (Foundation.Progress) -> Void
    ) async throws -> URL {
        guard let repoID = Repo.ID(rawValue: id) else {
            throw LocalAIError.generationFailed("Invalid Repository ID")
        }
        let revision = revision ?? "main"

        return try await upstream.downloadSnapshot(
            of: repoID,
            revision: revision,
            matching: patterns,
            progressHandler: { @MainActor progress in
                progressHandler(progress)
            }
        )
    }
}

private struct TokenizerBridge: MLXLMCommon.Tokenizer {
    private let upstream: any Tokenizers.Tokenizer

    init(_ upstream: any Tokenizers.Tokenizer) {
        self.upstream = upstream
    }

    func encode(text: String, addSpecialTokens: Bool) -> [Int] {
        upstream.encode(text: text, addSpecialTokens: addSpecialTokens)
    }

    func decode(tokenIds: [Int], skipSpecialTokens: Bool) -> String {
        upstream.decode(tokens: tokenIds, skipSpecialTokens: skipSpecialTokens)
    }

    func convertTokenToId(_ token: String) -> Int? {
        upstream.convertTokenToId(token)
    }

    func convertIdToToken(_ id: Int) -> String? {
        upstream.convertIdToToken(id)
    }

    var bosToken: String? { upstream.bosToken }
    var eosToken: String? { upstream.eosToken }
    var unknownToken: String? { upstream.unknownToken }

    func applyChatTemplate(
        messages: [[String: any Sendable]],
        tools: [[String: any Sendable]]?,
        additionalContext: [String: any Sendable]?
    ) throws -> [Int] {
        do {
            return try upstream.applyChatTemplate(
                messages: messages, tools: tools, additionalContext: additionalContext)
        } catch Tokenizers.TokenizerError.missingChatTemplate {
            throw MLXLMCommon.TokenizerError.missingChatTemplate
        }
    }
}

private struct TransformersLoader: MLXLMCommon.TokenizerLoader {
    public init() {}

    public func load(from directory: URL) async throws -> any MLXLMCommon.Tokenizer {
        let upstream = try await Tokenizers.AutoTokenizer.from(modelFolder: directory)
        return TokenizerBridge(upstream)
    }
}
