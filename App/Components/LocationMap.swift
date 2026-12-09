import MapKit
import SwiftUI

struct MapPin: Identifiable {
    let id: String
    let latitude: Double
    let longitude: Double
    let isLive: Bool
}

/// Full-screen map that shows the user, draws pins and reports where the user taps.
struct LocationMap: View {
    let pins: [MapPin]
    let user: CLLocationCoordinate2D?
    @Binding var camera: MapCameraPosition
    let onTap: (Double, Double) -> Void

    var body: some View {
        MapReader { proxy in
            Map(position: $camera) {
                if let user {
                    Annotation("", coordinate: user) {
                        UserDot()
                    }
                    .annotationTitles(.hidden)
                }
                ForEach(pins) { pin in
                    Annotation(
                        "",
                        coordinate: CLLocationCoordinate2D(latitude: pin.latitude, longitude: pin.longitude),
                        anchor: .bottom
                    ) {
                        BrandPin(isLive: pin.isLive)
                    }
                    .annotationTitles(.hidden)
                }
            }
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            .mapControls {
                MapCompass()
            }
            .onTapGesture { point in
                if let coordinate = proxy.convert(point, from: .local) {
                    onTap(coordinate.latitude, coordinate.longitude)
                }
            }
        }
    }
}

/// Dot that marks where the user is.
private struct UserDot: View {
    var body: some View {
        Circle()
            .fill(Theme.violet)
            .frame(width: 18, height: 18)
            .overlay(Circle().stroke(.white, lineWidth: 3))
            .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
            .background(Circle().fill(Theme.violet.opacity(0.18)).frame(width: 44, height: 44))
    }
}
