import Testing
import Application
import Domain
import Infrastructure
import Presentation

@MainActor
struct DriveViewModelTests {
    private struct FailingFinder: RouteFinder {
        struct Unreachable: Error {}

        func route(from start: Coordinates, to destination: Coordinates) async throws -> Route? {
            throw Unreachable()
        }
    }

    /// Finder that stays suspended until the test decides to answer.
    private actor ManualFinder: RouteFinder {
        private var continuation: CheckedContinuation<Route?, Never>?

        var isWaiting: Bool { continuation != nil }

        func route(from start: Coordinates, to destination: Coordinates) async throws -> Route? {
            await withCheckedContinuation { continuation = $0 }
        }

        func answer(_ route: Route?) {
            continuation?.resume(returning: route)
            continuation = nil
        }
    }

    private func point(_ latitude: Double, _ longitude: Double) throws -> Coordinates {
        try Coordinates(latitude: latitude, longitude: longitude)
    }

    private func makeRoute() throws -> Route {
        try Route(points: [try point(-12.06, -77.03), try point(-12.05, -77.02)])
    }

    private func makeViewModel(finder: any RouteFinder = FakeRouteFinder()) -> DriveViewModel {
        DriveViewModel(findRoute: FindRouteHandler(finder: finder))
    }

    // MARK: Points and taps

    @Test func firstTapSetsTheStart() async throws {
        let viewModel = makeViewModel()
        let first = try point(-12.06, -77.03)

        await viewModel.choose(latitude: -12.06, longitude: -77.03)

        #expect(viewModel.start == first)
        #expect(viewModel.destination == nil)
    }

    @Test func secondTapSetsTheDestination() async throws {
        let viewModel = makeViewModel()
        let first = try point(-12.06, -77.03)
        let second = try point(-12.05, -77.02)

        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)

        #expect(viewModel.start == first)
        #expect(viewModel.destination == second)
    }

    @Test func thirdTapStartsOver() async throws {
        let viewModel = makeViewModel()
        let third = try point(-11.42, -75.69)

        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)
        await viewModel.choose(latitude: -11.42, longitude: -75.69)

        #expect(viewModel.start == third)
        #expect(viewModel.destination == nil)
    }

    @Test func invalidTapIsIgnoredAndKeepsTheTurn() async throws {
        let viewModel = makeViewModel()
        let valid = try point(-12.06, -77.03)

        await viewModel.choose(latitude: 500, longitude: 0)
        #expect(viewModel.start == nil)

        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        #expect(viewModel.start == valid)
        #expect(viewModel.destination == nil)
    }

    @Test func clearForgetsEverything() async {
        let viewModel = makeViewModel()
        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)

        viewModel.clear()

        #expect(viewModel.start == nil)
        #expect(viewModel.destination == nil)
    }

    // MARK: Route

    @Test func firstTapDoesNotSearch() async {
        let fake = FakeRouteFinder()
        let viewModel = makeViewModel(finder: fake)

        await viewModel.choose(latitude: -12.06, longitude: -77.03)

        #expect(await fake.requests.isEmpty)
        #expect(viewModel.route == nil)
    }

    @Test func secondTapFindsTheRoute() async throws {
        let route = try makeRoute()
        let fake = FakeRouteFinder(result: route)
        let viewModel = makeViewModel(finder: fake)

        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)

        #expect(viewModel.route == route)
        #expect(viewModel.status == .idle)
        let requests = await fake.requests
        #expect(requests.count == 1)
        #expect(requests.first?.start == (try point(-12.06, -77.03)))
        #expect(requests.first?.destination == (try point(-12.05, -77.02)))
    }

    @Test func noRouteSetsRouteNotFoundAndKeepsThePoints() async throws {
        let viewModel = makeViewModel(finder: FakeRouteFinder(result: nil))

        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)

        #expect(viewModel.status == .failure(.routeNotFound))
        #expect(viewModel.route == nil)
        #expect(viewModel.start == (try point(-12.06, -77.03)))
        #expect(viewModel.destination == (try point(-12.05, -77.02)))
    }

    @Test func finderFailureIsUnexpected() async {
        let viewModel = makeViewModel(finder: FailingFinder())

        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)

        #expect(viewModel.status == .failure(.unexpected))
        #expect(viewModel.route == nil)
    }

    @Test func thirdTapDropsTheRoute() async throws {
        let viewModel = makeViewModel(finder: FakeRouteFinder(result: try makeRoute()))
        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)

        await viewModel.choose(latitude: -11.42, longitude: -75.69)

        #expect(viewModel.route == nil)
        #expect(viewModel.status == .idle)
    }

    @Test func clearDropsTheRoute() async throws {
        let viewModel = makeViewModel(finder: FakeRouteFinder(result: try makeRoute()))
        await viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.choose(latitude: -12.05, longitude: -77.02)

        viewModel.clear()

        #expect(viewModel.route == nil)
        #expect(viewModel.status == .idle)
    }

    @Test func staleAnswerIsDiscarded() async throws {
        let manual = ManualFinder()
        let viewModel = makeViewModel(finder: manual)
        let newStart = try point(-11.42, -75.69)
        await viewModel.choose(latitude: -12.06, longitude: -77.03)

        let secondTap = Task { await viewModel.choose(latitude: -12.05, longitude: -77.02) }
        for _ in 0..<1000 {
            if await manual.isWaiting { break }
            await Task.yield()
        }
        #expect(await manual.isWaiting)

        await viewModel.choose(latitude: -11.42, longitude: -75.69)
        await manual.answer(try makeRoute())
        await secondTap.value

        #expect(viewModel.route == nil)
        #expect(viewModel.start == newStart)
        #expect(viewModel.destination == nil)
        #expect(viewModel.status == .idle)
    }

    // MARK: Speed and time

    /// View model that already holds a one-degree route (about 111,195 m).
    private func makeViewModelWithRoute() async throws -> (DriveViewModel, FakeRouteFinder) {
        let route = try Route(points: [try point(0, 0), try point(1, 0)])
        let fake = FakeRouteFinder(result: route)
        let viewModel = makeViewModel(finder: fake)
        await viewModel.choose(latitude: 0, longitude: 0)
        await viewModel.choose(latitude: 1, longitude: 0)
        return (viewModel, fake)
    }

    @Test func defaultSpeedIsWalking() {
        let viewModel = makeViewModel()

        #expect(viewModel.speedOption == .walking)
        #expect(viewModel.speed == Speed.walking)
    }

    @Test func presetsMapToTheirSpeeds() {
        let viewModel = makeViewModel()

        viewModel.speedOption = .cycling
        #expect(viewModel.speed == Speed.cycling)

        viewModel.speedOption = .driving
        #expect(viewModel.speed == Speed.driving)
    }

    @Test func customUsesTheTypedValue() throws {
        let viewModel = makeViewModel()
        let twelve = try Speed(kilometersPerHour: 12)

        viewModel.speedOption = .custom
        viewModel.customSpeedText = "12"

        #expect(viewModel.speed == twelve)
    }

    @Test(arguments: ["", "abc", "0", "-3"])
    func invalidCustomTextHasNoSpeed(text: String) {
        let viewModel = makeViewModel()

        viewModel.speedOption = .custom
        viewModel.customSpeedText = text

        #expect(viewModel.speed == nil)
    }

    @Test func noRouteMeansNoDistanceNorTime() {
        let viewModel = makeViewModel()

        #expect(viewModel.distanceInMeters == nil)
        #expect(viewModel.travelTime == nil)
    }

    @Test func travelTimeUsesTheRouteAndTheSpeed() async throws {
        let (viewModel, _) = try await makeViewModelWithRoute()

        viewModel.speedOption = .custom
        viewModel.customSpeedText = "36"

        #expect(abs((viewModel.distanceInMeters ?? 0) - 111_195) < 10)
        #expect(abs((viewModel.travelTime ?? 0) - 11_119.5) < 1)
    }

    @Test func invalidSpeedKeepsTheDistanceButHasNoTime() async throws {
        let (viewModel, _) = try await makeViewModelWithRoute()

        viewModel.speedOption = .custom
        viewModel.customSpeedText = "abc"

        #expect(viewModel.distanceInMeters != nil)
        #expect(viewModel.travelTime == nil)
    }

    @Test func changingTheSpeedRecalculatesWithoutSearchingAgain() async throws {
        let (viewModel, fake) = try await makeViewModelWithRoute()

        viewModel.speedOption = .walking
        let walkingTime = try #require(viewModel.travelTime)
        viewModel.speedOption = .driving
        let drivingTime = try #require(viewModel.travelTime)

        #expect(abs(walkingTime - 8 * drivingTime) < 0.001)
        #expect(await fake.requests.count == 1)
    }
}
