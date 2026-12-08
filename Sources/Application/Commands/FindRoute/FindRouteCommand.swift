/// Input data to find a route between two points.
public struct FindRouteCommand: Sendable {
    public let startLatitude: Double
    public let startLongitude: Double
    public let destinationLatitude: Double
    public let destinationLongitude: Double

    public init(
        startLatitude: Double,
        startLongitude: Double,
        destinationLatitude: Double,
        destinationLongitude: Double
    ) {
        self.startLatitude = startLatitude
        self.startLongitude = startLongitude
        self.destinationLatitude = destinationLatitude
        self.destinationLongitude = destinationLongitude
    }
}
