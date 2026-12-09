import Domain

/// Device pairer that keeps the app running while the user confirms the pairing in Settings.
public struct KeepAliveDevicePairer: DevicePairer {
    private let base: any DevicePairer
    private let keepAlive: BackgroundKeepAlive

    public init(_ base: any DevicePairer, keepAlive: BackgroundKeepAlive) {
        self.base = base
        self.keepAlive = keepAlive
    }

    public func isPaired() async -> Bool {
        await base.isPaired()
    }

    public func pair(onProgress: @escaping @Sendable (PairingProgress) -> Void) async throws {
        await keepAlive.begin(.pairing)
        do {
            try await base.pair(onProgress: onProgress)
        } catch {
            await keepAlive.end(.pairing)
            throw error
        }
        await keepAlive.end(.pairing)
    }
}
