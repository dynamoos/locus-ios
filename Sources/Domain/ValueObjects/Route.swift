import Foundation

/// Ordered path between a start and a destination.
public struct Route: Equatable, Sendable {
    public let points: [Coordinates]

    public init(points: [Coordinates]) throws {
        guard points.count >= 2 else {
            throw DomainError.invalidRoute(pointCount: points.count)
        }
        self.points = points
    }

    public var distanceInMeters: Double {
        var total = 0.0
        for index in 1..<points.count {
            total += points[index - 1].distance(to: points[index])
        }
        return total
    }

    public func travelTime(at speed: Speed) -> TimeInterval {
        let metersPerSecond = speed.kilometersPerHour / 3.6
        return distanceInMeters / metersPerSecond
    }
}
