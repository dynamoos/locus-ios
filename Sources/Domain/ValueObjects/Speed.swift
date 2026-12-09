/// Travel speed in kilometers per hour, always positive and finite.
public struct Speed: Equatable, Sendable {
    public let kilometersPerHour: Double

    public init(kilometersPerHour: Double) throws {
        guard kilometersPerHour.isFinite, kilometersPerHour > 0 else {
            throw DomainError.invalidSpeed(kilometersPerHour)
        }
        self.kilometersPerHour = kilometersPerHour
    }

    public var metersPerSecond: Double {
        kilometersPerHour / 3.6
    }

    public static let walking = Speed(validated: 5)
    public static let cycling = Speed(validated: 15)
    public static let driving = Speed(validated: 40)

    private init(validated kilometersPerHour: Double) {
        self.kilometersPerHour = kilometersPerHour
    }
}
