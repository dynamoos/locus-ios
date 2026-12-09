import Foundation
import IdeviceFFI

/// Remote pairing record for the device's developer services.
enum PairingFile {
    /// Checks that the bytes form a readable pairing record.
    ///
    /// - Throws: If idevice rejects the bytes.
    static func validate(_ data: Data) throws {
        var handle: OpaquePointer?
        let failure = data.withUnsafeBytes { raw in
            rp_pairing_file_from_bytes(raw.bindMemory(to: UInt8.self).baseAddress, UInt(raw.count), &handle)
        }
        if let failure {
            let message = failure.pointee.message.map { String(cString: $0) } ?? "Invalid pairing file"
            idevice_error_free(failure)
            throw IdeviceError(message: message)
        }
        rp_pairing_file_free(handle)
    }
}
