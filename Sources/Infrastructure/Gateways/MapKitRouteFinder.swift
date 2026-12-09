import Domain
import MapKit

/// Driving route search backed by Apple's MapKit directions.
public struct MapKitRouteFinder: RouteFinder {
    public init() {}

    public func route(from start: Coordinates, to destination: Coordinates) async throws -> Route? {
        let request = MKDirections.Request()
        request.source = mapItem(for: start)
        request.destination = mapItem(for: destination)
        request.transportType = .automobile

        do {
            let response = try await MKDirections(request: request).calculate()
            guard let found = response.routes.first else { return nil }
            return makeRoute(from: found.polyline)
        } catch let error as MKError where error.code == .serverFailure || error.code == .directionsNotFound {
            // MapKit reports "no route between these points" as an error, not as an empty result.
            return nil
        }
    }

    private func mapItem(for coordinates: Coordinates) -> MKMapItem {
        let coordinate = CLLocationCoordinate2D(
            latitude: coordinates.latitude,
            longitude: coordinates.longitude
        )
        return MKMapItem(placemark: MKPlacemark(coordinate: coordinate))
    }

    private func makeRoute(from polyline: MKPolyline) -> Route? {
        let mapPoints = polyline.points()
        let points = (0..<polyline.pointCount).compactMap { index -> Coordinates? in
            let coordinate = mapPoints[index].coordinate
            return try? Coordinates(latitude: coordinate.latitude, longitude: coordinate.longitude)
        }
        return try? Route(points: points)
    }
}
