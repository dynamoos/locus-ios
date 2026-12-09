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

    // MARK: - Position along the route

    private func makeEquatorRoute() throws -> (route: Route, a: Coordinates, b: Coordinates, c: Coordinates) {
        let a = try point(0, 0)
        let b = try point(0, 1)
        let c = try point(0, 3)
        return (try Route(points: [a, b, c]), a, b, c)
    }

    private func isClose(_ lhs: Coordinates, _ rhs: Coordinates) -> Bool {
        abs(lhs.latitude - rhs.latitude) < 1e-9 && abs(lhs.longitude - rhs.longitude) < 1e-9
    }

    @Test func startsAtTheFirstPoint() throws {
        let (route, a, _, _) = try makeEquatorRoute()

        #expect(route.position(afterTraveling: 0) == a)
    }

    @Test func negativeDistanceStaysAtTheFirstPoint() throws {
        let (route, a, _, _) = try makeEquatorRoute()

        #expect(route.position(afterTraveling: -50) == a)
    }

    @Test func reachingAJointGivesThatPoint() throws {
        let (route, a, b, _) = try makeEquatorRoute()

        #expect(isClose(route.position(afterTraveling: a.distance(to: b)), b))
    }

    @Test func insideALegMovesInAStraightLine() throws {
        let (route, a, b, c) = try makeEquatorRoute()
        let quarterOfSecondLeg = a.distance(to: b) + b.distance(to: c) / 4

        let expected = try point(0, 1.5)

        #expect(isClose(route.position(afterTraveling: quarterOfSecondLeg), expected))
    }

    @Test func pastTheEndStaysAtTheLastPoint() throws {
        let (route, _, _, c) = try makeEquatorRoute()

        #expect(route.position(afterTraveling: route.distanceInMeters + 1_000) == c)
    }

    @Test func movesAlongLatitudeToo() throws {
        let south = try point(0, 0)
        let north = try point(2, 0)
        let route = try Route(points: [south, north])

        let halfway = route.position(afterTraveling: south.distance(to: north) / 2)

        #expect(isClose(halfway, try point(1, 0)))
    }
}
