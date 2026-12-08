import Application
import Infrastructure
import Presentation

/// Composition root that wires use cases to their adapters.
struct Container {
    let setLocation: SetLocationHandler

    init() {
        let controller = FakeLocationController()
        self.setLocation = SetLocationHandler(controller: controller)
    }

    @MainActor
    func makeTeleportViewModel() -> TeleportViewModel {
        TeleportViewModel(setLocation: setLocation)
    }
}
