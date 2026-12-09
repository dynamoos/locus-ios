import Domain

/// Use case that pairs the app with the device.
public struct PairDeviceHandler: Sendable {
    private let pairer: any DevicePairer

    public init(pairer: any DevicePairer) {
        self.pairer = pairer
    }

    public func execute(onProgress: @escaping @Sendable (PairingProgress) -> Void) async throws {
        try await pairer.pair(onProgress: onProgress)
    }
}
