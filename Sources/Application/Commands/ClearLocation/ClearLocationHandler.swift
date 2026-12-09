import Domain

/// Use case that returns the device to its real location.
public struct ClearLocationHandler: Sendable {
    private let controller: any LocationController
    private let store: any SimulationStore

    public init(controller: any LocationController, store: any SimulationStore) {
        self.controller = controller
        self.store = store
    }

    public func execute() async throws {
        try await controller.clear()
        await store.save(nil)
    }
}
