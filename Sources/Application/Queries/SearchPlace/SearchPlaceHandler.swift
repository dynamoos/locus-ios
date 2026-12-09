import Domain
import Foundation

/// Use case that finds the best place matching a free-text query.
public struct SearchPlaceHandler: Sendable {
    private let searcher: any PlaceSearcher

    public init(searcher: any PlaceSearcher) {
        self.searcher = searcher
    }

    public func execute(_ query: SearchPlaceQuery) async throws -> Place? {
        let text = query.query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }
        return try await searcher.search(text).first
    }
}
