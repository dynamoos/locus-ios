import Foundation

/// Failure reported by the idevice library; translated by the adapter before crossing the port.
struct DeviceError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}
