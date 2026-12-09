import Domain

/// Use case that tells whether the app is already paired with the device.
public struct CheckPairingHandler: Sendable {
    private let pairer: any DevicePairer

    public init(pairer: any DevicePairer) {
        self.pairer = pairer
    }

    public func execute() async -> Bool {
        await pairer.isPaired()
    }
}
