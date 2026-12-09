import Foundation
import IdeviceFFI

/// Remote pairing record for the device's developer services.
final class PairingFile {
    let handle: OpaquePointer

    /// Reads a pairing record from its bytes.
    ///
    /// - Throws: If idevice rejects the bytes.
    init(_ data: Data) throws {
        var handle: OpaquePointer?
        let failure = data.withUnsafeBytes { raw in
            rp_pairing_file_from_bytes(raw.bindMemory(to: UInt8.self).baseAddress, UInt(raw.count), &handle)
        }
        try IdeviceError.check(failure)
        guard let handle else { throw IdeviceError(message: "Empty pairing file") }
        self.handle = handle
    }

    deinit {
        rp_pairing_file_free(handle)
    }
}
