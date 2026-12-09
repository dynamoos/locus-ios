import Foundation
import IdeviceFFI

/// Remote pairing record for the device's developer services.
// Each instance is used by one task at a time and never shared afterwards.
final class PairingFile: @unchecked Sendable {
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

    /// Wraps a pairing record already opened by idevice.
    init(handle: OpaquePointer) {
        self.handle = handle
    }

    deinit {
        rp_pairing_file_free(handle)
    }

    /// Saves the pairing record to disk.
    ///
    /// - Throws: If idevice cannot write the file.
    func write(to url: URL) throws {
        try IdeviceError.check(rp_pairing_file_write(handle, url.path))
    }
}
