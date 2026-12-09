import Domain
import Foundation

/// Simulation store backed by user defaults.
public struct UserDefaultsSimulationStore: SimulationStore {
    private let suiteName: String?
    private let key = "simulatedLocation"

    public init(suiteName: String? = nil) {
        self.suiteName = suiteName
    }

    public func load() async -> Coordinates? {
        guard let pair = defaults.array(forKey: key) as? [Double], pair.count == 2 else { return nil }
        return try? Coordinates(latitude: pair[0], longitude: pair[1])
    }

    public func save(_ coordinates: Coordinates?) async {
        if let coordinates {
            defaults.set([coordinates.latitude, coordinates.longitude], forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }

    private var defaults: UserDefaults {
        suiteName.flatMap(UserDefaults.init(suiteName:)) ?? .standard
    }
}
