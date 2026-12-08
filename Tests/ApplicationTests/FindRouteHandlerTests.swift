import Testing
import Application
import Domain
import Infrastructure

struct FindRouteHandlerTests {
    private func makeRoute() throws -> Route {
        try Route(points: [
            try Coordinates(latitude: -12.06, longitude: -77.03),
            try Coordinates(latitude: -12.05, longitude: -77.02),
        ])
    }

    private func makeCommand(
        startLatitude: Double = -12.06,
        destinationLatitude: Double = -12.05
    ) -> FindRouteCommand {
        FindRouteCommand(
            startLatitude: startLatitude,
            startLongitude: -77.03,
            destinationLatitude: destinationLatitude,
            destinationLongitude: -77.02
        )
    }

    @Test func returnsTheRouteFromTheFinder() async throws {
        let route = try makeRoute()
        let handler = FindRouteHandler(finder: FakeRouteFinder(result: route))

        let found = try await handler.execute(makeCommand())

        #expect(found == route)
    }

    @Test func passesTheValidatedPoints() async throws {
        let fake = FakeRouteFinder(result: try makeRoute())
        let handler = FindRouteHandler(finder: fake)

        _ = try await handler.execute(makeCommand())

        let requests = await fake.requests
        #expect(requests.count == 1)
        #expect(requests.first?.start.latitude == -12.06)
        #expect(requests.first?.destination.latitude == -12.05)
    }

    @Test func returnsNilWhenThereIsNoRoute() async throws {
        let handler = FindRouteHandler(finder: FakeRouteFinder(result: nil))

        let found = try await handler.execute(makeCommand())

        #expect(found == nil)
    }

    @Test func rejectsInvalidCoordinatesWithoutReachingTheFinder() async throws {
        let fake = FakeRouteFinder(result: try makeRoute())
        let handler = FindRouteHandler(finder: fake)

        await #expect(throws: DomainError.invalidLatitude(500)) {
            try await handler.execute(makeCommand(startLatitude: 500))
        }
        #expect(await fake.requests.isEmpty)
    }

    @Test func sameStartAndDestinationNeverReachesTheFinder() async throws {
        let fake = FakeRouteFinder(result: try makeRoute())
        let handler = FindRouteHandler(finder: fake)

        let samePoint = FindRouteCommand(
            startLatitude: -12.05,
            startLongitude: -77.02,
            destinationLatitude: -12.05,
            destinationLongitude: -77.02
        )

        let found = try await handler.execute(samePoint)

        #expect(found == nil)
        #expect(await fake.requests.isEmpty)
    }
}
