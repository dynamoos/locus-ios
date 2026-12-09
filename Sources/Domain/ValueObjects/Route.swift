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

    /// Point reached after traveling a distance in meters, clamped to the route ends (straight line within each leg).
    public func position(afterTraveling meters: Double) -> Coordinates {
        guard meters > 0 else { return points[0] }

        var remaining = meters
        for index in 1..<points.count {
            let from = points[index - 1]
            let to = points[index]
            let leg = from.distance(to: to)
            guard leg > 0 else { continue }

            if remaining <= leg {
                let fraction = remaining / leg
                let latitude = from.latitude + (to.latitude - from.latitude) * fraction
                let longitude = from.longitude + (to.longitude - from.longitude) * fraction
                // A point between two valid coordinates is always valid; the fallback never runs.
                return (try? Coordinates(latitude: latitude, longitude: longitude)) ?? from
            }
            remaining -= leg
        }
        return points[points.count - 1]
    }
}
