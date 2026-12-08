/// Input data to search for a place by free text.
public struct SearchPlaceCommand: Sendable {
    public let query: String

    public init(query: String) {
        self.query = query
    }
}
