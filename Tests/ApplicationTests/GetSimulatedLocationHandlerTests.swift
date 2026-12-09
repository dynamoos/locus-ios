import Testing
import Application
import Domain
import Infrastructure

struct GetSimulatedLocationHandlerTests {
    @Test func returnsTheSavedPoint() async throws {
        let store = FakeSimulationStore()
        let lima = try Coordinates(latitude: -12.06, longitude: -77.03)
        await store.save(lima)

        #expect(await GetSimulatedLocationHandler(store: store).execute() == lima)
    }
}
