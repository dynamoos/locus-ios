import Foundation

/// One pairing attempt: advertises an identity and completes the handshake when the device connects.
// Only `cancel()` runs on another thread, and it only writes to the listener's wake pipe.
final class PairingSession: @unchecked Sendable {
    let hostName: String
    private let host: PairableHost
    private let listener: PairingListener
    private let advertisement: BonjourAdvertisement

    private init(hostName: String, host: PairableHost, listener: PairingListener, advertisement: BonjourAdvertisement) {
        self.hostName = hostName
        self.host = host
        self.listener = listener
        self.advertisement = advertisement
    }

    /// Creates the identity and starts advertising it.
    ///
    /// - Throws: If the identity or the network port cannot be created.
    static func start(hostName: String) async throws -> PairingSession {
        let host = try PairableHost(name: hostName)
        let listener = try PairingListener()
        let name = host.serviceName, txtRecords = host.txtRecords, port = listener.port
        let advertisement = await BonjourAdvertisement(name: name, txtRecords: txtRecords, port: port)
        return PairingSession(hostName: hostName, host: host, listener: listener, advertisement: advertisement)
    }

    /// Waits for the device and returns the new pairing record, blocking until it ends.
    ///
    /// - Throws: `CancellationError` if cancelled, or another error if the handshake fails.
    func complete(onCode: @escaping @Sendable (String) -> Void) throws -> PairingFile {
        let connection = try listener.waitForDevice()
        defer { close(connection) }
        return try host.accept(socket: connection, onCode: onCode)
    }

    func cancel() {
        listener.cancel()
    }

    func stopAdvertising() async {
        await advertisement.stop()
    }
}
