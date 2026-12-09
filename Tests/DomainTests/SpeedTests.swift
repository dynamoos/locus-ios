import Testing
import Domain

struct SpeedTests {
    @Test func acceptsAPositiveSpeed() throws {
        let speed = try Speed(kilometersPerHour: 12)

        #expect(speed.kilometersPerHour == 12)
    }

    @Test(arguments: [0.0, -5.0])
    func rejectsZeroAndNegativeSpeeds(value: Double) {
        #expect(throws: DomainError.invalidSpeed(value)) {
            try Speed(kilometersPerHour: value)
        }
    }

    @Test(arguments: [Double.nan, Double.infinity])
    func rejectsNonFiniteSpeeds(value: Double) {
        #expect(throws: DomainError.self) {
            try Speed(kilometersPerHour: value)
        }
    }

    @Test func presetsHaveTheExpectedValues() {
        #expect(Speed.walking.kilometersPerHour == 5)
        #expect(Speed.cycling.kilometersPerHour == 15)
        #expect(Speed.driving.kilometersPerHour == 40)
    }

    @Test func convertsToMetersPerSecond() throws {
        let speed = try Speed(kilometersPerHour: 36)

        #expect(abs(speed.metersPerSecond - 10) < 1e-9)
    }
}
