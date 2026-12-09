import Foundation
import IdeviceFFI

/// Remote pairing record that lets this app open the iPhone's developer tunnel.
enum PairingFile {
    /// Throws when idevice cannot read the bytes as a pairing record.
    static func validate(_ data: Data) throws {
        var handle: OpaquePointer?
        let failure = data.withUnsafeBytes { raw in
            rp_pairing_file_from_bytes(raw.bindMemory(to: UInt8.self).baseAddress, UInt(raw.count), &handle)
        }
        if let failure {
            let message = failure.pointee.message.map { String(cString: $0) } ?? "Invalid pairing file"
            idevice_error_free(failure)
            throw DeviceError(message: message)
        }
        rp_pairing_file_free(handle)
    }
}
