import Testing
import Application
import Domain
import Infrastructure

struct SearchPlaceHandlerTests {
    private func makePlace(_ name: String, latitude: Double, longitude: Double) throws -> Place {
        Place(name: name, coordinates: try Coordinates(latitude: latitude, longitude: longitude))
    }

    @Test func returnsTheFirstResult() async throws {
        let lima = try makePlace("Lima", latitude: -12.06, longitude: -77.03)
        let cusco = try makePlace("Cusco", latitude: -13.52, longitude: -71.97)
        let handler = SearchPlaceHandler(searcher: FakePlaceSearcher(results: [lima, cusco]))

        let place = try await handler.execute(SearchPlaceCommand(query: "peru"))

        #expect(place == lima)
    }

    @Test func returnsNilWhenNothingIsFound() async throws {
        let handler = SearchPlaceHandler(searcher: FakePlaceSearcher(results: []))

        let place = try await handler.execute(SearchPlaceCommand(query: "nowhere"))

        #expect(place == nil)
    }

    @Test func blankQueryNeverReachesTheSearcher() async throws {
        let fake = FakePlaceSearcher(results: [try makePlace("Lima", latitude: -12.06, longitude: -77.03)])
        let handler = SearchPlaceHandler(searcher: fake)

        let place = try await handler.execute(SearchPlaceCommand(query: "   "))

        #expect(place == nil)
        #expect(await fake.queries.isEmpty)
    }

    @Test func passesTheTrimmedQuery() async throws {
        let fake = FakePlaceSearcher()
        let handler = SearchPlaceHandler(searcher: fake)

        _ = try await handler.execute(SearchPlaceCommand(query: "  lima  "))

        #expect(await fake.queries == ["lima"])
    }
}
