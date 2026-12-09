import MapKit
import Presentation
import SwiftUI

struct TeleportView: View {
    @Bindable var viewModel: TeleportViewModel
    @State private var camera: MapCameraPosition = .automatic

    var body: some View {
        VStack(spacing: 16) {
            SearchBar(
                text: $viewModel.searchText,
                onSubmit: {
                    Task {
                        await viewModel.search()
                        if viewModel.status == .idle, let chosen = viewModel.chosen {
                            camera = .region(
                                MKCoordinateRegion(
                                    center: CLLocationCoordinate2D(
                                        latitude: chosen.latitude,
                                        longitude: chosen.longitude
                                    ),
                                    span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
                                )
                            )
                        }
                    }
                },
                onUse: { latitude, longitude in
                    viewModel.choose(latitude: latitude, longitude: longitude)
                }
            )

            LocationMap(
                pins: pins,
                camera: $camera,
                onTap: { latitude, longitude in
                    viewModel.choose(latitude: latitude, longitude: longitude)
                }
            )
            .frame(maxHeight: .infinity)

            TextField("teleport.latitude", text: $viewModel.latitude)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numbersAndPunctuation)
            TextField("teleport.longitude", text: $viewModel.longitude)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numbersAndPunctuation)

            Button("teleport.setLocation") {
                Task { await viewModel.submit() }
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.status == .loading)

            Button("teleport.backToReal") {
                Task { await viewModel.clear() }
            }
            .buttonStyle(.bordered)
            .disabled(viewModel.status == .loading)

            if let statusText {
                Text(statusText)
            }
        }
        .padding()
    }

    private var pins: [MapPin] {
        guard let chosen = viewModel.chosen else { return [] }
        return [
            MapPin(
                id: "chosen",
                title: "teleport.chosenSpot",
                latitude: chosen.latitude,
                longitude: chosen.longitude
            )
        ]
    }

    private var statusText: LocalizedStringKey? {
        switch viewModel.status {
        case .idle: nil
        case .loading: "teleport.status.loading"
        case .success: "teleport.status.success"
        case .cleared: "teleport.status.cleared"
        case .failure(.notANumber): "teleport.status.notANumber"
        case .failure(.outOfRange): "teleport.status.outOfRange"
        case .failure(.placeNotFound): "teleport.status.placeNotFound"
        case .failure(.unexpected): "teleport.status.unexpected"
        }
    }
}
