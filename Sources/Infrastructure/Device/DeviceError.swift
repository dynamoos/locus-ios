import Foundation

/// Failure reported by the idevice library.
struct DeviceError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}
