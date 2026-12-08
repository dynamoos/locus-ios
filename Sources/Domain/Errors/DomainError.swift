/// Business-rule failures raised by the domain.
public enum DomainError: Error, Equatable, Sendable {
    case invalidLatitude(Double)
    case invalidLongitude(Double)
    case invalidSpeed(Double)
    case invalidRoute(pointCount: Int)
}
