/// Failures reported by the device location controller.
public enum LocationControllerError: Error, Equatable, Sendable {
    case notPaired
    case unreachable
}
