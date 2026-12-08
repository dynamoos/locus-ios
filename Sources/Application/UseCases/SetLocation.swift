import Domain

/// Use case that spoofs the device GPS to a validated location.
public struct SetLocation: Sendable {
    private let controller: any LocationController

    public init(controller: any LocationController) {
        self.controller = controller
    }

    public func execute(latitude: Double, longitude: Double) async throws {
        let coordinates = try Coordinates(latitude: latitude, longitude: longitude)
        try await controller.set(coordinates)
    }
}
