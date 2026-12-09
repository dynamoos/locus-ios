import Application
import Infrastructure
import Presentation

/// Composition root that wires use cases to their adapters.
struct Container {
    let setLocation: SetLocationHandler
    let clearLocation: ClearLocationHandler
    let searchPlace: SearchPlaceHandler

    init() {
        let controller = FakeLocationController()
        self.setLocation = SetLocationHandler(controller: controller)
        self.clearLocation = ClearLocationHandler(controller: controller)
        self.searchPlace = SearchPlaceHandler(searcher: MapKitPlaceSearcher())
    }

    @MainActor
    func makeTeleportViewModel() -> TeleportViewModel {
        TeleportViewModel(
            setLocation: setLocation,
            clearLocation: clearLocation,
            searchPlace: searchPlace
        )
    }
}
