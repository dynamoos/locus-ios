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

    private struct FailingSearcher: PlaceSearcher {
        struct Unreachable: Error {}

        func search(_ query: String) async throws -> [Place] {
            throw Unreachable()
        }
    }

    private func makeViewModel(
        finder: any RouteFinder = FakeRouteFinder(),
        searcher: any PlaceSearcher = FakePlaceSearcher()
    ) -> DriveViewModel {
        DriveViewModel(
            findRoute: FindRouteHandler(finder: finder),
            searchPlace: SearchPlaceHandler(searcher: searcher)
        )
    }

    private func makeLima() throws -> Place {
        Place(name: "Lima", coordinates: try point(-12.06398, -77.0392))
    }

    // MARK: Points and taps

    @Test func firstTapSetsTheStart() throws {
        let viewModel = makeViewModel()
        let first = try point(-12.06, -77.03)

        viewModel.choose(latitude: -12.06, longitude: -77.03)

        #expect(viewModel.start == first)
        #expect(viewModel.destination == nil)
    }

    @Test func secondTapSetsTheDestination() throws {
        let viewModel = makeViewModel()
        let first = try point(-12.06, -77.03)
        let second = try point(-12.05, -77.02)

        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)

        #expect(viewModel.start == first)
        #expect(viewModel.destination == second)
    }

    @Test func laterTapsReplaceTheDestinationAndKeepTheStart() throws {
        let viewModel = makeViewModel()
        let first = try point(-12.06, -77.03)
        let third = try point(-11.42, -75.69)

        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)
        viewModel.choose(latitude: -11.42, longitude: -75.69)

        #expect(viewModel.start == first)
        #expect(viewModel.destination == third)
    }

    @Test func invalidTapIsIgnored() throws {
        let viewModel = makeViewModel()
        let valid = try point(-12.06, -77.03)
        let destination = try point(-12.05, -77.02)

        viewModel.choose(latitude: 500, longitude: 0)
        #expect(viewModel.start == nil)

        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: 0, longitude: 999)
        #expect(viewModel.start == valid)
        #expect(viewModel.destination == nil)

        viewModel.choose(latitude: -12.05, longitude: -77.02)
        viewModel.choose(latitude: 500, longitude: 0)
        #expect(viewModel.destination == destination)
    }

    @Test func clearForgetsEverything() {
        let viewModel = makeViewModel()
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)

        viewModel.clear()

        #expect(viewModel.start == nil)
        #expect(viewModel.destination == nil)
    }

    // MARK: Route

    @Test func tapsDoNotSearchTheRoute() async {
        let fake = FakeRouteFinder()
        let viewModel = makeViewModel(finder: fake)

        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)

        #expect(await fake.requests.isEmpty)
        #expect(viewModel.route == nil)
        #expect(viewModel.status == .idle)
    }

    @Test func planRouteFindsTheRoute() async throws {
        let route = try makeRoute()
        let fake = FakeRouteFinder(result: route)
        let viewModel = makeViewModel(finder: fake)
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)

        await viewModel.planRoute()

        #expect(viewModel.route == route)
        #expect(viewModel.status == .idle)
        let requests = await fake.requests
        #expect(requests.count == 1)
        #expect(requests.first?.start == (try point(-12.06, -77.03)))
        #expect(requests.first?.destination == (try point(-12.05, -77.02)))
    }

    @Test func planRouteWithoutBothPointsDoesNothing() async {
        let fake = FakeRouteFinder()
        let viewModel = makeViewModel(finder: fake)

        await viewModel.planRoute()
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        await viewModel.planRoute()

        #expect(await fake.requests.isEmpty)
        #expect(viewModel.route == nil)
        #expect(viewModel.status == .idle)
    }

    @Test func noRouteSetsRouteNotFoundAndKeepsThePoints() async throws {
        let viewModel = makeViewModel(finder: FakeRouteFinder(result: nil))
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)

        await viewModel.planRoute()

        #expect(viewModel.status == .failure(.routeNotFound))
        #expect(viewModel.route == nil)
        #expect(viewModel.start == (try point(-12.06, -77.03)))
        #expect(viewModel.destination == (try point(-12.05, -77.02)))
    }

    @Test func finderFailureIsUnexpected() async {
        let viewModel = makeViewModel(finder: FailingFinder())
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)

        await viewModel.planRoute()

        #expect(viewModel.status == .failure(.unexpected))
        #expect(viewModel.route == nil)
    }

    @Test func changingTheDestinationDropsTheRoute() async throws {
        let viewModel = makeViewModel(finder: FakeRouteFinder(result: try makeRoute()))
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)
        await viewModel.planRoute()

        viewModel.choose(latitude: -11.42, longitude: -75.69)

        #expect(viewModel.route == nil)
        #expect(viewModel.status == .idle)
    }

    @Test func changingTheDestinationClearsAFailure() async {
        let viewModel = makeViewModel(finder: FakeRouteFinder(result: nil))
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)
        await viewModel.planRoute()

        viewModel.choose(latitude: -11.42, longitude: -75.69)

        #expect(viewModel.status == .idle)
    }

    @Test func clearDropsTheRoute() async throws {
        let viewModel = makeViewModel(finder: FakeRouteFinder(result: try makeRoute()))
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)
        await viewModel.planRoute()

        viewModel.clear()

        #expect(viewModel.route == nil)
        #expect(viewModel.status == .idle)
    }

    @Test func staleAnswerIsDiscarded() async throws {
        let manual = ManualFinder()
        let viewModel = makeViewModel(finder: manual)
        let start = try point(-12.06, -77.03)
        let newDestination = try point(-11.42, -75.69)
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)

        let planning = Task { await viewModel.planRoute() }
        for _ in 0..<1000 {
            if await manual.isWaiting { break }
            await Task.yield()
        }
        #expect(await manual.isWaiting)

        viewModel.choose(latitude: -11.42, longitude: -75.69)
        await manual.answer(try makeRoute())
        await planning.value

        #expect(viewModel.route == nil)
        #expect(viewModel.start == start)
        #expect(viewModel.destination == newDestination)
        #expect(viewModel.status == .idle)
    }

    // MARK: Search

    @Test func searchSetsTheStartWhenThereIsNone() async throws {
        let lima = try makeLima()
        let viewModel = makeViewModel(searcher: FakePlaceSearcher(results: [lima]))
        viewModel.searchText = "lima"

        await viewModel.search()

        #expect(viewModel.start == lima.coordinates)
        #expect(viewModel.destination == nil)
        #expect(viewModel.status == .idle)
    }

    @Test func searchSetsTheDestinationWhenThereIsAStart() async throws {
        let lima = try makeLima()
        let viewModel = makeViewModel(searcher: FakePlaceSearcher(results: [lima]))
        viewModel.choose(latitude: -11.42, longitude: -75.69)
        viewModel.searchText = "lima"

        await viewModel.search()

        #expect(viewModel.start == (try point(-11.42, -75.69)))
        #expect(viewModel.destination == lima.coordinates)
        #expect(viewModel.status == .idle)
    }

    @Test func searchReplacesTheDestinationAndDropsTheRoute() async throws {
        let lima = try makeLima()
        let viewModel = makeViewModel(
            finder: FakeRouteFinder(result: try makeRoute()),
            searcher: FakePlaceSearcher(results: [lima])
        )
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)
        await viewModel.planRoute()
        viewModel.searchText = "lima"

        await viewModel.search()

        #expect(viewModel.start == (try point(-12.06, -77.03)))
        #expect(viewModel.destination == lima.coordinates)
        #expect(viewModel.route == nil)
    }

    @Test func searchSendsTheTypedQuery() async throws {
        let fake = FakePlaceSearcher(results: [try makeLima()])
        let viewModel = makeViewModel(searcher: fake)
        viewModel.searchText = "lima"

        await viewModel.search()

        #expect(await fake.queries == ["lima"])
    }

    @Test func searchWithNoResultsKeepsThePointsAndFlagsIt() async throws {
        let viewModel = makeViewModel()
        viewModel.choose(latitude: -12.06, longitude: -77.03)
        viewModel.choose(latitude: -12.05, longitude: -77.02)
        viewModel.searchText = "nowhere"

        await viewModel.search()

        #expect(viewModel.status == .failure(.placeNotFound))
        #expect(viewModel.start == (try point(-12.06, -77.03)))
        #expect(viewModel.destination == (try point(-12.05, -77.02)))
    }

    @Test func searchFailureIsUnexpected() async {
        let viewModel = makeViewModel(searcher: FailingSearcher())
        viewModel.searchText = "lima"

        await viewModel.search()

        #expect(viewModel.status == .failure(.unexpected))
    }

    // MARK: Speed and time

    /// View model that already holds a one-degree route (about 111,195 m).
    private func makeViewModelWithRoute() async throws -> (DriveViewModel, FakeRouteFinder) {
        let route = try Route(points: [try point(0, 0), try point(1, 0)])
        let fake = FakeRouteFinder(result: route)
        let viewModel = makeViewModel(finder: fake)
        viewModel.choose(latitude: 0, longitude: 0)
        viewModel.choose(latitude: 1, longitude: 0)
        await viewModel.planRoute()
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

    @Test func defaultCustomSpeedIsThirty() throws {
        let viewModel = makeViewModel()
        let thirty = try Speed(kilometersPerHour: 30)

        viewModel.speedOption = .custom

        #expect(viewModel.customSpeed == 30)
        #expect(viewModel.speed == thirty)
    }

    @Test func customUsesTheSliderValue() throws {
        let viewModel = makeViewModel()
        let twelve = try Speed(kilometersPerHour: 12)

        viewModel.speedOption = .custom
        viewModel.customSpeed = 12

        #expect(viewModel.speed == twelve)
    }

    @Test(arguments: [0, -3, Double.nan, Double.infinity])
    func invalidCustomSpeedHasNoSpeed(value: Double) {
        let viewModel = makeViewModel()

        viewModel.speedOption = .custom
        viewModel.customSpeed = value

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
        viewModel.customSpeed = 36

        #expect(abs((viewModel.distanceInMeters ?? 0) - 111_195) < 10)
        #expect(abs((viewModel.travelTime ?? 0) - 11_119.5) < 1)
    }

    @Test func invalidSpeedKeepsTheDistanceButHasNoTime() async throws {
        let (viewModel, _) = try await makeViewModelWithRoute()

        viewModel.speedOption = .custom
        viewModel.customSpeed = 0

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
