/// Remembers the simulated location across app launches.
public protocol SimulationStore: Sendable {
    /// Returns the saved location, if any.
    func load() async -> Coordinates?

    /// Saves the location, or forgets it when nil.
    func save(_ coordinates: Coordinates?) async
}
