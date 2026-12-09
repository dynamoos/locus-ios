import MapKit
import SwiftUI

struct MapPin: Identifiable {
    let id: String
    let title: LocalizedStringKey
    let latitude: Double
    let longitude: Double
}

/// Map that draws pins and reports where the user taps.
struct LocationMap: View {
    let pins: [MapPin]
    var path: [CLLocationCoordinate2D] = []
    @Binding var camera: MapCameraPosition
    let onTap: (Double, Double) -> Void

    var body: some View {
        MapReader { proxy in
            Map(position: $camera) {
                ForEach(pins) { pin in
                    Marker(
                        pin.title,
                        coordinate: CLLocationCoordinate2D(
                            latitude: pin.latitude,
                            longitude: pin.longitude
                        )
                    )
                }
                MapPolyline(coordinates: path)
                    .stroke(.blue, lineWidth: 5)
            }
            .onTapGesture { point in
                if let coordinate = proxy.convert(point, from: .local) {
                    onTap(coordinate.latitude, coordinate.longitude)
                }
            }
        }
    }
}
