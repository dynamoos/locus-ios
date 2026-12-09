import Foundation
import IdeviceFFI

/// Failure reported by the idevice library.
struct IdeviceError: LocalizedError {
    let message: String
    var errorDescription: String? { message }

    /// Throws the failure returned by an idevice call, if any.
    static func check(_ failure: UnsafeMutablePointer<IdeviceFfiError>?) throws {
        guard let failure else { return }
        let message = failure.pointee.message.map { String(cString: $0) } ?? "Unknown idevice error"
        idevice_error_free(failure)
        throw IdeviceError(message: message)
    }
}
