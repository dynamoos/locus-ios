import Foundation
import Testing
import Domain
import Infrastructure

struct UserDefaultsSimulationStoreTests {
    private func makeStore() -> UserDefaultsSimulationStore {
        let name = "locus.tests.\(UUID().uuidString)"
        return UserDefaultsSimulationStore(suiteName: name)
    }

    @Test func remembersTheSavedPoint() async throws {
        let store = makeStore()
        let lima = try Coordinates(latitude: -12.06, longitude: -77.03)

        await store.save(lima)

        #expect(await store.load() == lima)
    }

    @Test func forgetsThePointWhenSavingNil() async throws {
        let store = makeStore()
        await store.save(try Coordinates(latitude: -12.06, longitude: -77.03))

        await store.save(nil)

        #expect(await store.load() == nil)
    }
}
