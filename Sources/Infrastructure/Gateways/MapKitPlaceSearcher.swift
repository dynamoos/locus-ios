import Domain
import MapKit

/// Place search backed by Apple's MapKit local search.
public struct MapKitPlaceSearcher: PlaceSearcher {
    public init() {}

    public func search(_ query: String) async throws -> [Place] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query

        let response: MKLocalSearch.Response
        do {
            response = try await MKLocalSearch(request: request).start()
        } catch MKError.placemarkNotFound {
            return []
        } catch {
            throw PlaceSearchError.unavailable
        }

        return response.mapItems.compactMap { item in
            let coordinate = item.placemark.coordinate
            guard let name = item.name,
                  let coordinates = try? Coordinates(
                      latitude: coordinate.latitude,
                      longitude: coordinate.longitude
                  )
            else { return nil }
            return Place(name: name, coordinates: coordinates)
        }
    }
}
