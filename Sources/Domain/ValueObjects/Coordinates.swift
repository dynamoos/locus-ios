import Foundation

/// Immutable geographic point validated on creation.
public struct Coordinates: Equatable, Sendable {
    public let latitude: Double
    public let longitude: Double

    public init(latitude: Double, longitude: Double) throws {
        guard (-90.0...90.0).contains(latitude) else {
            throw DomainError.invalidLatitude(latitude)
        }
        guard (-180.0...180.0).contains(longitude) else {
            throw DomainError.invalidLongitude(longitude)
        }
        self.latitude = latitude
        self.longitude = longitude
    }
}
