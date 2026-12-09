import Domain

/// Use case that returns the device to its real location.
public struct ClearLocationHandler: Sendable {
    private let controller: any LocationController

    public init(controller: any LocationController) {
        self.controller = controller
    }

    public func execute() async throws {
        try await controller.clear()
    }
}
