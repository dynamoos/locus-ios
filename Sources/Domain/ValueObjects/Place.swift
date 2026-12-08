/// Named point on the map returned by a search.
public struct Place: Equatable, Sendable {
    public let name: String
    public let coordinates: Coordinates

    public init(name: String, coordinates: Coordinates) {
        self.name = name
        self.coordinates = coordinates
    }
}
