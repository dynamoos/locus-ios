import Foundation

/// Failure reported by the idevice library.
struct IdeviceError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}
