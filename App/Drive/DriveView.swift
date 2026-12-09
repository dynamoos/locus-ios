import MapKit
import Presentation
import SwiftUI

struct DriveView: View {
    let viewModel: DriveViewModel
    @State private var camera: MapCameraPosition = .automatic

    var body: some View {
        VStack(spacing: 12) {
            LocationMap(
                pins: pins,
                path: path,
                camera: $camera,
                onTap: { latitude, longitude in
                    viewModel.choose(latitude: latitude, longitude: longitude)
                }
            )
            HStack {
                Button("drive.clear") {
                    viewModel.clear()
                }
                Button("drive.planRoute") {
                    Task { await viewModel.planRoute() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.start == nil || viewModel.destination == nil)
            }
            .padding(.horizontal)
        }
    }

    private var pins: [MapPin] {
        var result: [MapPin] = []
        if let start = viewModel.start {
            result.append(MapPin(
                id: "start",
                title: "drive.start",
                latitude: start.latitude,
                longitude: start.longitude
            ))
        }
        if let destination = viewModel.destination {
            result.append(MapPin(
                id: "destination",
                title: "drive.destination",
                latitude: destination.latitude,
                longitude: destination.longitude
            ))
        }
        return result
    }

    private var path: [CLLocationCoordinate2D] {
        (viewModel.route?.points ?? []).map {
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
        }
    }
}
