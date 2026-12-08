/// Port for controlling the device's simulated GPS location.
public protocol LocationController: Sendable {
    /// Overrides the device GPS with a simulated location.
    ///
    /// - Throws: If the device is not reachable.
    func set(_ coordinates: Coordinates) async throws

    /// Resets the device GPS back to its real location.
    func clear() async throws
}
