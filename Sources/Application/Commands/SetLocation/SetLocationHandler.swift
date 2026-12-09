import Domain

/// Use case that spoofs the device GPS to a validated location.
public struct SetLocationHandler: Sendable {
    private let controller: any LocationController
    private let store: any SimulationStore

    public init(controller: any LocationController, store: any SimulationStore) {
        self.controller = controller
        self.store = store
    }

    public func execute(_ command: SetLocationCommand) async throws {
        let coordinates = try Coordinates(
            latitude: command.latitude,
            longitude: command.longitude
        )
        try await controller.set(coordinates)
        await store.save(coordinates)
    }
}
