import Testing
import Application
import Domain
import Infrastructure

struct ClearLocationHandlerTests {
    @Test func resetsTheControllerToItsRealLocation() async throws {
        let fake = FakeLocationController()
        try await fake.set(Coordinates(latitude: -12.06, longitude: -77.03))
        let handler = ClearLocationHandler(controller: fake)

        try await handler.execute()

        #expect(await fake.current == nil)
    }
}
