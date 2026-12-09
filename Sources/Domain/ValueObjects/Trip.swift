import Foundation

/// Distance covered along a route; never moves backwards or past the end.
public struct Trip: Equatable, Sendable {
    public let route: Route
    public private(set) var traveledMeters = 0.0

    public init(route: Route) {
        self.route = route
    }

    public var position: Coordinates {
        route.position(afterTraveling: traveledMeters)
    }

    public var progress: Double {
        let total = route.distanceInMeters
        guard total > 0 else { return 1 }
        return traveledMeters / total
    }

    public var isFinished: Bool {
        traveledMeters >= route.distanceInMeters
    }

    public mutating func advance(seconds: TimeInterval, at speed: Speed) {
        guard seconds > 0 else { return }
        let metersPerSecond = speed.kilometersPerHour / 3.6
        traveledMeters = min(traveledMeters + metersPerSecond * seconds, route.distanceInMeters)
    }
}
