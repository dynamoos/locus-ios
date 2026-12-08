import Domain

/// In-memory stand-in for the device, used to run the app and tests without an iPhone.
public actor FakeLocationController: LocationController {
    public private(set) var current: Coordinates?

    public init() {}

    public func set(_ coordinates: Coordinates) async throws {
        current = coordinates
    }

    public func clear() async throws {
        current = nil
    }
}
