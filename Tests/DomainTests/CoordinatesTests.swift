import Testing
import Domain

struct CoordinatesTests {
    @Test func keepsValidValues() throws {
        let lima = try Coordinates(latitude: -12.06, longitude: -77.03)

        #expect(lima.latitude == -12.06)
        #expect(lima.longitude == -77.03)
    }

    @Test(arguments: [-90.0, 90.0])
    func acceptsLatitudeLimits(latitude: Double) throws {
        _ = try Coordinates(latitude: latitude, longitude: 0)
    }

    @Test(arguments: [-180.0, 180.0])
    func acceptsLongitudeLimits(longitude: Double) throws {
        _ = try Coordinates(latitude: 0, longitude: longitude)
    }

    @Test(arguments: [-90.1, 90.1, Double.nan])
    func rejectsInvalidLatitude(latitude: Double) {
        #expect(throws: DomainError.self) {
            try Coordinates(latitude: latitude, longitude: 0)
        }
    }

    @Test(arguments: [-180.1, 180.1, Double.nan])
    func rejectsInvalidLongitude(longitude: Double) {
        #expect(throws: DomainError.self) {
            try Coordinates(latitude: 0, longitude: longitude)
        }
    }
}
