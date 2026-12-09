import Domain
import Foundation

/// Location controller that drives the device's developer services through idevice.
public actor DeviceLocationController: LocationController {
    private let pairingFile: URL
    private let host: String
    private let port: UInt16
    private var session: DeviceSession?

    public init(pairingFile: URL, host: String = "10.7.0.1", port: UInt16 = 49152) {
        self.pairingFile = pairingFile
        self.host = host
        self.port = port
    }

    public func set(_ coordinates: Coordinates) async throws {
        try run { try $0.set(latitude: coordinates.latitude, longitude: coordinates.longitude) }
    }

    public func clear() async throws {
        try run { try $0.clear() }
        session = nil
    }

    // A dropped tunnel is retried once with a fresh connection.
    private func run(_ action: (DeviceSession) throws -> Void) throws {
        do {
            try action(try openSession())
        } catch is IdeviceError {
            session = nil
            do {
                try action(try openSession())
            } catch is IdeviceError {
                session = nil
                throw LocationControllerError.unreachable
            }
        }
    }

    private func openSession() throws -> DeviceSession {
        if let session { return session }
        let pairing: PairingFile
        do {
            pairing = try PairingFile(Data(contentsOf: pairingFile))
        } catch {
            throw LocationControllerError.notPaired
        }
        let session = try DeviceSession.connect(host: host, port: port, pairing: pairing)
        self.session = session
        return session
    }
}
