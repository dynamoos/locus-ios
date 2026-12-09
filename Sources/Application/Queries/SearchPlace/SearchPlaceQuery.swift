/// Input data to search for a place by free text.
public struct SearchPlaceQuery: Sendable {
    public let query: String

    public init(query: String) {
        self.query = query
    }
}
