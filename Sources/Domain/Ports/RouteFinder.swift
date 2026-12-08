/// Finds a route between two points, or nil when none exists.
public protocol RouteFinder: Sendable {
    func route(from start: Coordinates, to destination: Coordinates) async throws -> Route?
}
