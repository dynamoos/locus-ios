import Domain

/// Use case that finds a route between two validated points.
public struct FindRouteHandler: Sendable {
    private let finder: any RouteFinder

    public init(finder: any RouteFinder) {
        self.finder = finder
    }

    public func execute(_ command: FindRouteCommand) async throws -> Route? {
        let start = try Coordinates(
            latitude: command.startLatitude,
            longitude: command.startLongitude
        )
        let destination = try Coordinates(
            latitude: command.destinationLatitude,
            longitude: command.destinationLongitude
        )
        guard start != destination else { return nil }
        return try await finder.route(from: start, to: destination)
    }
}
