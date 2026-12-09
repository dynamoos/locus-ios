import Domain

/// Location controller that keeps the app running while a simulated location is active.
public struct KeepAliveLocationController: LocationController {
    private let base: any LocationController
    private let keepAlive: BackgroundKeepAlive

    public init(_ base: any LocationController, keepAlive: BackgroundKeepAlive) {
        self.base = base
        self.keepAlive = keepAlive
    }

    public func set(_ coordinates: Coordinates) async throws {
        try await base.set(coordinates)
        await keepAlive.begin(.simulatedLocation)
    }

    public func clear() async throws {
        try await base.clear()
        await keepAlive.end(.simulatedLocation)
    }
}
