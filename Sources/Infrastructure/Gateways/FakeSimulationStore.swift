import Domain

/// In-memory simulation store, used to run tests without touching the disk.
public actor FakeSimulationStore: SimulationStore {
    private var saved: Coordinates?

    public init() {}

    public func load() async -> Coordinates? {
        saved
    }

    public func save(_ coordinates: Coordinates?) async {
        saved = coordinates
    }
}
