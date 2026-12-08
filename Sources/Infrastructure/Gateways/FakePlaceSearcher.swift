import Domain

/// In-memory stand-in for the search service, used to run the app and tests offline.
public actor FakePlaceSearcher: PlaceSearcher {
    public private(set) var queries: [String] = []
    private let results: [Place]

    public init(results: [Place] = []) {
        self.results = results
    }

    public func search(_ query: String) async throws -> [Place] {
        queries.append(query)
        return results
    }
}
