import Application
import Infrastructure

/// Composition root that wires use cases to their adapters.
struct Container {
    let setLocation: SetLocation

    init() {
        let controller = FakeLocationController()
        self.setLocation = SetLocation(controller: controller)
    }

    @MainActor
    func makeTeleportViewModel() -> TeleportViewModel {
        TeleportViewModel(setLocation: setLocation)
    }
}
