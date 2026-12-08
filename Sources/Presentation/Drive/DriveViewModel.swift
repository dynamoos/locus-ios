import Domain
import Observation

/// State and actions of the drive screen.
@MainActor
@Observable
public final class DriveViewModel {
    public private(set) var start: Coordinates?
    public private(set) var destination: Coordinates?

    public init() {}

    public func choose(latitude: Double, longitude: Double) async {
        guard let point = try? Coordinates(latitude: latitude, longitude: longitude) else { return }
        if start == nil {
            start = point
        } else if destination == nil {
            destination = point
        } else {
            start = point
            destination = nil
        }
    }

    public func clear() {
        start = nil
        destination = nil
    }
}
