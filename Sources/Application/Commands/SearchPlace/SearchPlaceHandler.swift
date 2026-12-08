import Domain
import Foundation

/// Use case that finds the best place matching a free-text query.
public struct SearchPlaceHandler: Sendable {
    private let searcher: any PlaceSearcher

    public init(searcher: any PlaceSearcher) {
        self.searcher = searcher
    }

    public func execute(_ command: SearchPlaceCommand) async throws -> Place? {
        let query = command.query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return nil }
        return try await searcher.search(query).first
    }
}
