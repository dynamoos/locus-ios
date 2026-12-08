import Testing
import Domain
import Presentation

@MainActor
struct DriveViewModelTests {
    private func point(_ latitude: Double, _ longitude: Double) throws -> Coordinates {
        try Coordinates(latitude: latitude, longitude: longitude)
    }

    @Test func firstTapSetsTheStart() async throws {
        let viewModel = DriveViewModel()
        let first = try point(-12.06, -77.03)

        await viewModel.choose(latitude: -12.06, longitude: -77.03)

        #expect(viewModel.start == first)
        #expect(viewModel.destination == nil)
    }

    @Test func secondTapSetsTheDestination() async throws {
        let viewModel = DriveViewModel()
        let first = try point(-12.06, -77.03)
        let second = try point(-12.05, -77.02)

        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)

        #expect(viewModel.start == first)
        #expect(viewModel.destination == second)
    }

    @Test func thirdTapStartsOver() async throws {
        let viewModel = DriveViewModel()
        let third = try point(-11.42, -75.69)

        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)
        await viewModel.choose(latitude: -11.42, longitude: -75.69)

        #expect(viewModel.start == third)
        #expect(viewModel.destination == nil)
    }

    @Test func invalidTapIsIgnoredAndKeepsTheTurn() async throws {
        let viewModel = DriveViewModel()
        let valid = try point(-12.06, -77.03)

        await viewModel.choose(latitude: 500, longitude: 0)
        #expect(viewModel.start == nil)

        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        #expect(viewModel.start == valid)
        #expect(viewModel.destination == nil)
    }

    @Test func clearForgetsEverything() async {
        let viewModel = DriveViewModel()
        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)

        viewModel.clear()

        #expect(viewModel.start == nil)
        #expect(viewModel.destination == nil)
    }
}
