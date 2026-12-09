import Foundation
import IdeviceFFI

/// Open connection to the device's simulated location service.
// Only used on the location controller's serial queue, one call at a time.
final class DeviceSession: @unchecked Sendable {
    private var adapter: OpaquePointer?
    private var handshake: OpaquePointer?
    private var server: OpaquePointer?
    private var location: OpaquePointer?

    private init() {}

    // Each piece depends on the previous one, so they are released in reverse order.
    deinit {
        location_simulation_free(location)
        remote_server_free(server)
        rsd_handshake_free(handshake)
        adapter_free(adapter)
    }

    /// Opens the tunnel and the simulated location service.
    ///
    /// - Throws: If the device rejects the pairing record or cannot be reached.
    static func connect(host: String, port: UInt16, pairing: PairingFile) throws -> DeviceSession {
        let session = DeviceSession()
        var address = try socketAddress(host: host, port: port)

        let tunnel = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                tunnel_create_rppairing(
                    $0, socklen_t(MemoryLayout<sockaddr_in>.size), "Locus",
                    pairing.handle, nil, nil, &session.adapter, &session.handshake
                )
            }
        }
        try IdeviceError.check(tunnel)
        try IdeviceError.check(remote_server_connect_rsd(session.adapter, session.handshake, &session.server))
        try IdeviceError.check(location_simulation_new(session.server, &session.location))
        return session
    }

    func set(latitude: Double, longitude: Double) throws {
        try IdeviceError.check(location_simulation_set(location, latitude, longitude))
    }

    func clear() throws {
        try IdeviceError.check(location_simulation_clear(location))
    }

    private static func socketAddress(host: String, port: UInt16) throws -> sockaddr_in {
        var address = sockaddr_in()
        address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = port.bigEndian
        guard inet_pton(AF_INET, host, &address.sin_addr) == 1 else {
            throw IdeviceError(message: "Invalid device address \(host)")
        }
        return address
    }
}
