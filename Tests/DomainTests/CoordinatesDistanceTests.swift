import Testing
import Domain

struct CoordinatesDistanceTests {
    @Test func distanceToItselfIsZero() throws {
        let point = try Coordinates(latitude: -12.06, longitude: -77.03)

        #expect(point.distance(to: point) == 0)
    }

    @Test func oneDegreeOfLatitudeIsAboutOneHundredElevenKilometers() throws {
        let origin = try Coordinates(latitude: 0, longitude: 0)
        let oneDegreeNorth = try Coordinates(latitude: 1, longitude: 0)

        let meters = origin.distance(to: oneDegreeNorth)

        #expect(abs(meters - 111_195) < 10)
    }

    @Test func distanceIsSymmetric() throws {
        let lima = try Coordinates(latitude: -12.0464, longitude: -77.0428)
        let tarma = try Coordinates(latitude: -11.4200, longitude: -75.6874)

        #expect(lima.distance(to: tarma) == tarma.distance(to: lima))
    }

    // Reference computed independently on the WGS84 ellipsoid (geographiclib).
    @Test func matchesAKnownDistance() throws {
        let lima = try Coordinates(latitude: -12.0464, longitude: -77.0428)
        let tarma = try Coordinates(latitude: -11.4200, longitude: -75.6874)

        let meters = lima.distance(to: tarma)

        #expect(abs(meters - 163_191) < 500)
    }
}
