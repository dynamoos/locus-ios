import Domain
import Foundation

/// Location controller that drives the device's developer services through idevice.
public actor DeviceLocationController: LocationController {
    private let pairingFile: URL
    private let host: String
    private let fallbackPort: UInt16
    private var session: DeviceSession?

    public init(pairingFile: URL, host: String = "10.7.0.1", fallbackPort: UInt16 = 49152) {
        self.pairingFile = pairingFile
        self.host = host
        self.fallbackPort = fallbackPort
    }

    public func set(_ coordinates: Coordinates) async throws {
        try await run { try $0.set(latitude: coordinates.latitude, longitude: coordinates.longitude) }
    }

    public func clear() async throws {
        try await run { try $0.clear() }
        session = nil
    }

    // A dropped tunnel is retried once with a fresh connection.
    private func run(_ action: (DeviceSession) throws -> Void) async throws {
        do {
            try action(try await openSession())
        } catch is IdeviceError {
            session = nil
            do {
                try action(try await openSession())
            } catch is IdeviceError {
                session = nil
                throw LocationControllerError.unreachable
            }
        }
    }

    private func openSession() async throws -> DeviceSession {
        if let session { return session }
        let pairing: PairingFile
        do {
            pairing = try PairingFile(Data(contentsOf: pairingFile))
        } catch {
            throw LocationControllerError.notPaired
        }
        let port = await RemotePairingPortFinder.find() ?? fallbackPort
        // Another call may have connected while the port was being looked up.
        if let session { return session }
        let session = try DeviceSession.connect(host: host, port: port, pairing: pairing)
        // Connecting can refresh the pairing record, so the updated copy is kept.
        try? pairing.write(to: pairingFile)
        self.session = session
        return session
    }
}
