/// Step reached while pairing with the device.
public enum PairingProgress: Equatable, Sendable {
    case advertised(hostName: String)
    case code(String)
}
