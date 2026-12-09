import Foundation
import Testing
import Domain

struct TripTests {
    private let tenMetersPerSecond = try! Speed(kilometersPerHour: 36)

    private func makeRoute() throws -> (route: Route, start: Coordinates, end: Coordinates) {
        let start = try Coordinates(latitude: 0, longitude: 0)
        let end = try Coordinates(latitude: 0, longitude: 1)
        return (try Route(points: [start, end]), start, end)
    }

    private func isClose(_ lhs: Double, _ rhs: Double) -> Bool {
        abs(lhs - rhs) < 1e-6
    }

    @Test func startsAtTheBeginning() throws {
        let (route, start, _) = try makeRoute()

        let trip = Trip(route: route)

        #expect(trip.traveledMeters == 0)
        #expect(trip.progress == 0)
        #expect(trip.position == start)
        #expect(!trip.isFinished)
    }

    @Test func advancesBySpeedTimesTime() throws {
        let (route, _, _) = try makeRoute()
        var trip = Trip(route: route)

        trip.advance(seconds: 60, at: tenMetersPerSecond)

        #expect(isClose(trip.traveledMeters, 600))
        #expect(isClose(trip.progress, 600 / route.distanceInMeters))
    }

    @Test func changingSpeedAddsBothStretches() throws {
        let (route, _, _) = try makeRoute()
        var trip = Trip(route: route)

        trip.advance(seconds: 60, at: tenMetersPerSecond)
        trip.advance(seconds: 60, at: try Speed(kilometersPerHour: 72))

        #expect(isClose(trip.traveledMeters, 600 + 1_200))
    }

    @Test func negativeTimeDoesNotMoveBack() throws {
        let (route, _, _) = try makeRoute()
        var trip = Trip(route: route)

        trip.advance(seconds: 60, at: tenMetersPerSecond)
        trip.advance(seconds: -30, at: tenMetersPerSecond)

        #expect(isClose(trip.traveledMeters, 600))
    }

    @Test func passingTheEndFinishesAtTheLastPoint() throws {
        let (route, _, end) = try makeRoute()
        var trip = Trip(route: route)

        trip.advance(seconds: 1_000_000, at: tenMetersPerSecond)

        #expect(trip.traveledMeters == route.distanceInMeters)
        #expect(trip.progress == 1)
        #expect(trip.position == end)
        #expect(trip.isFinished)
    }

    @Test func aRouteWithoutLengthIsAlreadyFinished() throws {
        let spot = try Coordinates(latitude: 0, longitude: 0)
        let trip = Trip(route: try Route(points: [spot, spot]))

        #expect(trip.progress == 1)
        #expect(trip.isFinished)
    }
}
