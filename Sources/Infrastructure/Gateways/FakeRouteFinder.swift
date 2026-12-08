import Domain

/// In-memory stand-in for the routing service, used to run the app and tests offline.
public actor FakeRouteFinder: RouteFinder {
    public struct Request: Equatable, Sendable {
        public let start: Coordinates
        public let destination: Coordinates
    }

    public private(set) var requests: [Request] = []
    private let result: Route?

    public init(result: Route? = nil) {
        self.result = result
    }

    public func route(from start: Coordinates, to destination: Coordinates) async throws -> Route? {
        requests.append(Request(start: start, destination: destination))
        return result
    }
}
