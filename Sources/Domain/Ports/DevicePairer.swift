/// Pairs this app with the device as a trusted developer host.
public protocol DevicePairer: Sendable {
    /// Tells whether a pairing with the device is already saved.
    func isPaired() async -> Bool

    /// Waits until the user confirms the pairing in Settings.
    ///
    /// - Parameter onProgress: Receives each step the user must follow.
    /// - Throws: If the pairing fails or is cancelled.
    func pair(onProgress: @escaping @Sendable (PairingProgress) -> Void) async throws
}
