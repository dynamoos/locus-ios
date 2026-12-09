import Testing
import Application
import Domain
import Infrastructure
import Presentation

@MainActor
struct TeleportViewModelTests {
    private struct FailingSearcher: PlaceSearcher {
        struct Unreachable: Error {}

        func search(_ query: String) async throws -> [Place] {
            throw Unreachable()
        }
    }

    private struct OfflineSearcher: PlaceSearcher {
        func search(_ query: String) async throws -> [Place] {
            throw PlaceSearchError.unavailable
        }
    }

    private func makeViewModel(
        searcher: any PlaceSearcher = FakePlaceSearcher()
    ) -> (TeleportViewModel, FakeLocationController) {
        let fake = FakeLocationController()
        let viewModel = TeleportViewModel(
            setLocation: SetLocationHandler(controller: fake),
            clearLocation: ClearLocationHandler(controller: fake),
            searchPlace: SearchPlaceHandler(searcher: searcher)
        )
        return (viewModel, fake)
    }

    @Test func rejectsTextThatIsNotANumber() async {
        let (viewModel, fake) = makeViewModel()
        viewModel.latitude = "hola"
        viewModel.longitude = "0"

        await viewModel.submit()

        #expect(viewModel.status == .failure(.notANumber))
        #expect(await fake.current == nil)
    }

    @Test func rejectsOutOfRangeLatitude() async {
        let (viewModel, fake) = makeViewModel()
        viewModel.latitude = "500"
        viewModel.longitude = "0"

        await viewModel.submit()

        #expect(viewModel.status == .failure(.outOfRange))
        #expect(await fake.current == nil)
    }

    @Test func setsLocationOnSuccess() async {
        let (viewModel, fake) = makeViewModel()
        viewModel.latitude = "-12.06"
        viewModel.longitude = "-77.03"

        await viewModel.submit()

        #expect(viewModel.status == .success)
        let current = await fake.current
        #expect(current?.latitude == -12.06)
        #expect(current?.longitude == -77.03)
    }

    @Test func choosingAPointFillsTheFields() {
        let (viewModel, _) = makeViewModel()

        viewModel.choose(latitude: -12.06398, longitude: -77.0392)

        #expect(viewModel.latitude == "-12.06398")
        #expect(viewModel.longitude == "-77.03920")
    }

    @Test func chosenIsTheTypedPoint() {
        let (viewModel, _) = makeViewModel()
        viewModel.latitude = "-12.06"
        viewModel.longitude = "-77.03"

        #expect(viewModel.chosen?.latitude == -12.06)
        #expect(viewModel.chosen?.longitude == -77.03)
    }

    @Test func chosenIsNilWhenTheFieldsAreNotAValidPoint() {
        let (viewModel, _) = makeViewModel()

        viewModel.latitude = "hola"
        viewModel.longitude = "0"
        #expect(viewModel.chosen == nil)

        viewModel.latitude = "500"
        #expect(viewModel.chosen == nil)
    }

    @Test func aPointChosenOnTheMapCanBeSubmitted() async {
        let (viewModel, fake) = makeViewModel()
        viewModel.choose(latitude: -12.06398, longitude: -77.0392)

        await viewModel.submit()

        #expect(viewModel.status == .success)
        let current = await fake.current
        #expect(current?.latitude == -12.06398)
        #expect(current?.longitude == -77.0392)
    }

    @Test func clearingAfterSettingResetsTheLocation() async {
        let (viewModel, fake) = makeViewModel()
        viewModel.choose(latitude: -12.06398, longitude: -77.0392)
        await viewModel.submit()

        await viewModel.clear()

        #expect(viewModel.status == .cleared)
        #expect(await fake.current == nil)
    }

    @Test func clearingKeepsTheChosenPoint() async {
        let (viewModel, _) = makeViewModel()
        viewModel.choose(latitude: -12.06398, longitude: -77.0392)
        await viewModel.submit()

        await viewModel.clear()

        #expect(viewModel.latitude == "-12.06398")
        #expect(viewModel.longitude == "-77.03920")
        #expect(viewModel.chosen != nil)
    }

    @Test func searchMovesThePointToTheFirstResult() async throws {
        let lima = Place(name: "Lima", coordinates: try Coordinates(latitude: -12.06398, longitude: -77.0392))
        let (viewModel, _) = makeViewModel(searcher: FakePlaceSearcher(results: [lima]))
        viewModel.searchText = "lima"

        await viewModel.search()

        #expect(viewModel.status == .idle)
        #expect(viewModel.latitude == "-12.06398")
        #expect(viewModel.longitude == "-77.03920")
        #expect(viewModel.chosen == lima.coordinates)
    }

    @Test func searchWithNoResultsFailsAndKeepsThePoint() async {
        let (viewModel, _) = makeViewModel()
        viewModel.choose(latitude: -12.06398, longitude: -77.0392)
        viewModel.searchText = "nowhere"

        await viewModel.search()

        #expect(viewModel.status == .failure(.placeNotFound))
        #expect(viewModel.latitude == "-12.06398")
    }

    @Test func searchFailureIsUnexpected() async {
        let (viewModel, _) = makeViewModel(searcher: FailingSearcher())
        viewModel.searchText = "lima"

        await viewModel.search()

        #expect(viewModel.status == .failure(.unexpected))
    }

    @Test func searchWithoutConnectionAsksToCheckIt() async {
        let (viewModel, _) = makeViewModel(searcher: OfflineSearcher())
        viewModel.searchText = "lima"

        await viewModel.search()

        #expect(viewModel.status == .failure(.searchUnavailable))
    }
}
