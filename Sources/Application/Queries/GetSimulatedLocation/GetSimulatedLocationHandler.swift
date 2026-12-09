import Domain

/// Use case that returns the location being simulated, if any.
public struct GetSimulatedLocationHandler: Sendable {
    private let store: any SimulationStore

    public init(store: any SimulationStore) {
        self.store = store
    }

    public func execute() async -> Coordinates? {
        await store.load()
    }
}
