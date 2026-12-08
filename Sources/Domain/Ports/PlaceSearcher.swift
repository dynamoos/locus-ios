/// Finds places from free text.
public protocol PlaceSearcher: Sendable {
    func search(_ query: String) async throws -> [Place]
}
