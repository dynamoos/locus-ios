import Domain
import Foundation

/// Location controller that drives the device's developer services through idevice.
public actor DeviceLocationController: LocationController {
    private let pairingFile: URL
    private let host: String
    private let fallbackPort: UInt16
    private var session: DeviceSession?
    // idevice calls block while they wait on lower-priority threads, so they run on a low-priority queue.
    private let queue = DispatchQueue(label: "locus.device-location", qos: .utility)

    public init(pairingFile: URL, host: String = "10.7.0.1", fallbackPort: UInt16 = 49152) {
        self.pairingFile = pairingFile
        self.host = host
        self.fallbackPort = fallbackPort
    }

    public func set(_ coordinates: Coordinates) async throws {
        let latitude = coordinates.latitude, longitude = coordinates.longitude
        try await run { try $0.set(latitude: latitude, longitude: longitude) }
    }

    public func clear() async throws {
        try await run { try $0.clear() }
        session = nil
    }

    // A dropped tunnel is retried once with a fresh connection.
    private func run(_ action: @escaping @Sendable (DeviceSession) throws -> Void) async throws {
        do {
            try await runOnce(action)
        } catch is IdeviceError {
            do {
                try await runOnce(action)
            } catch is IdeviceError {
                throw LocationControllerError.unreachable
            }
        }
    }

    private func runOnce(_ action: @escaping @Sendable (DeviceSession) throws -> Void) async throws {
        let used = try await openSession()
        do {
            try await perform { try action(used) }
        } catch {
            // Another call may already have replaced the broken session with a working one.
            if session === used { session = nil }
            throw error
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
        let host = self.host, pairingFile = self.pairingFile
        let session = try await perform {
            let session = try DeviceSession.connect(host: host, port: port, pairing: pairing)
            // Connecting can refresh the pairing record, so the updated copy is kept.
            try? pairing.write(to: pairingFile)
            return session
        }
        // Another call may have connected while this one was connecting.
        if let existing = self.session { return existing }
        self.session = session
        return session
    }

    private func perform<T: Sendable>(_ work: @escaping @Sendable () throws -> T) async throws -> T {
        try await withCheckedThrowingContinuation { continuation in
            queue.async { continuation.resume(with: Result { try work() }) }
        }
    }
}
