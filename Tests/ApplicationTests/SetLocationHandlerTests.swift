import Testing
import Domain
import Infrastructure
@testable import Application

struct SetLocationHandlerTests {
    @Test func setsValidCoordinatesOnTheController() async throws {
        let fake = FakeLocationController()
        let handler = SetLocationHandler(controller: fake)

        try await handler.execute(SetLocationCommand(latitude: -12.06, longitude: -77.03))

        let current = await fake.current
        #expect(current?.latitude == -12.06)
        #expect(current?.longitude == -77.03)
    }

    @Test func rejectsInvalidLatitudeWithoutTouchingTheController() async throws {
        let fake = FakeLocationController()
        let handler = SetLocationHandler(controller: fake)

        await #expect(throws: DomainError.invalidLatitude(500)) {
            try await handler.execute(SetLocationCommand(latitude: 500, longitude: 0))
        }

        #expect(await fake.current == nil)
    }
}
