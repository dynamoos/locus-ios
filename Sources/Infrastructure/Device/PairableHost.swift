import Foundation
import IdeviceFFI

/// Identity this app presents to the device while pairing.
final class PairableHost {
    let serviceName: String
    let txtRecords: [String: Data]
    private let handle: OpaquePointer

    /// Creates a pairing identity with the given name.
    ///
    /// - Throws: If idevice cannot create the identity.
    init(name: String) throws {
        var handle: OpaquePointer?
        var serviceID: UnsafeMutablePointer<CChar>?
        var txt: UnsafeMutablePointer<UInt8>?
        var txtLength: UInt = 0
        let failure = pairable_host_prepare(name, nil, false, &handle, &serviceID, &txt, &txtLength, nil)
        defer {
            idevice_string_free(serviceID)
            idevice_data_free(txt, txtLength)
        }
        guard failure == nil, let handle, let serviceID, let txt else {
            pairable_host_free(handle)
            try IdeviceError.check(failure)
            throw IdeviceError(message: "Pairing identity is incomplete")
        }
        self.handle = handle
        serviceName = String(cString: serviceID)
        txtRecords = Self.records(fromPlist: Data(bytes: txt, count: Int(txtLength)))
    }

    deinit {
        pairable_host_free(handle)
    }

    /// Runs the pairing handshake on a connected socket, blocking until it ends.
    ///
    /// - Throws: If the user cancels or the handshake fails.
    func accept(socket: Int32, onCode: @escaping @Sendable (String) -> Void) throws -> PairingFile {
        let codeBox = CodeBox(onCode)
        var peer: UnsafeMutablePointer<RpPairingPeerDeviceC>?
        var pairing: OpaquePointer?
        let failure = withExtendedLifetime(codeBox) {
            pairable_host_accept_fd(
                handle, socket,
                { code, context in
                    guard let code, let context else { return }
                    Unmanaged<CodeBox>.fromOpaque(context).takeUnretainedValue().onCode(String(cString: code))
                },
                Unmanaged.passUnretained(codeBox).toOpaque(),
                &peer, &pairing
            )
        }
        rppairing_peer_device_free(peer)
        guard failure == nil, let pairing else {
            rp_pairing_file_free(pairing)
            try IdeviceError.check(failure)
            throw IdeviceError(message: "Pairing finished without a pairing record")
        }
        return PairingFile(handle: pairing)
    }

    // idevice describes the Bonjour TXT records as an XML property list.
    private static func records(fromPlist data: Data) -> [String: Data] {
        let plist = try? PropertyListSerialization.propertyList(from: data, format: nil)
        let dictionary = plist as? [String: Any] ?? [:]
        return dictionary.compactMapValues { value in
            switch value {
            case let text as String: Data(text.utf8)
            case let data as Data: data
            case let number as NSNumber: Data(number.stringValue.utf8)
            default: nil
            }
        }
    }
}

/// Carries the Swift code callback through idevice's C context pointer.
private final class CodeBox {
    let onCode: @Sendable (String) -> Void

    init(_ onCode: @escaping @Sendable (String) -> Void) {
        self.onCode = onCode
    }
}
