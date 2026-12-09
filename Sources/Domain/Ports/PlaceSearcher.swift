/// Finds places from free text.
public protocol PlaceSearcher: Sendable {
    /// Returns the places matching the free text.
    ///
    /// - Throws: If the search service is not reachable.
    func search(_ query: String) async throws -> [Place]
}
