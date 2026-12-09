import MapKit
import SwiftUI

extension MapCameraPosition {
    /// Camera centered on a point and zoomed to roughly two kilometers.
    static func centered(latitude: Double, longitude: Double) -> MapCameraPosition {
        .region(
            MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
                span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
            )
        )
    }
}
