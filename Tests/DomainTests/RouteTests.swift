import Testing
import Domain

struct RouteTests {
    private func point(_ latitude: Double, _ longitude: Double) throws -> Coordinates {
        try Coordinates(latitude: latitude, longitude: longitude)
    }

    @Test func needsAtLeastTwoPoints() throws {
        let single = try point(0, 0)

        #expect(throws: DomainError.invalidRoute(pointCount: 0)) {
            try Route(points: [])
        }
        #expect(throws: DomainError.invalidRoute(pointCount: 1)) {
            try Route(points: [single])
        }
    }

    @Test func distanceSumsEveryLeg() throws {
        let a = try point(0, 0)
        let b = try point(0, 1)
        let c = try point(1, 1)

        let route = try Route(points: [a, b, c])

        #expect(route.distanceInMeters == a.distance(to: b) + b.distance(to: c))
    }

    @Test func aBendMakesTheRouteLongerThanTheStraightLine() throws {
        let a = try point(0, 0)
        let b = try point(0, 1)
        let c = try point(1, 1)

        let route = try Route(points: [a, b, c])

        #expect(route.distanceInMeters > a.distance(to: c))
    }

    @Test func travelTimeFollowsTheSpeed() throws {
        let route = try Route(points: [try point(0, 0), try point(1, 0)])
        let tenMetersPerSecond = try Speed(kilometersPerHour: 36)

        let seconds = route.travelTime(at: tenMetersPerSecond)

        #expect(abs(seconds - 11_119.5) < 1)
    }

    @Test func doublingTheSpeedHalvesTheTime() throws {
        let route = try Route(points: [try point(0, 0), try point(1, 0)])
        let slow = try Speed(kilometersPerHour: 10)
        let fast = try Speed(kilometersPerHour: 20)

        #expect(abs(route.travelTime(at: slow) - 2 * route.travelTime(at: fast)) < 0.001)
    }
}
