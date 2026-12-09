import Domain
import MapKit
import Presentation
import SwiftUI

struct DriveView: View {
    @Bindable var viewModel: DriveViewModel
    @State private var camera: MapCameraPosition = .automatic

    var body: some View {
        VStack(spacing: 12) {
            SearchBar(
                text: $viewModel.searchText,
                onSubmit: {
                    Task {
                        await viewModel.search()
                        if viewModel.status == .idle, let found = viewModel.destination ?? viewModel.start {
                            camera = .region(
                                MKCoordinateRegion(
                                    center: CLLocationCoordinate2D(
                                        latitude: found.latitude,
                                        longitude: found.longitude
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
            .padding(.horizontal)
            LocationMap(
                pins: pins,
                path: path,
                camera: $camera,
                onTap: { latitude, longitude in
                    viewModel.choose(latitude: latitude, longitude: longitude)
                }
            )
            .overlay {
                if viewModel.status == .loading {
                    ZStack {
                        Color.black.opacity(0.25)
                        ProgressView("drive.loading")
                            .padding()
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            Picker("drive.speed", selection: $viewModel.speedOption) {
                ForEach(DriveViewModel.SpeedOption.allCases, id: \.self) { option in
                    Image(systemName: icon(for: option))
                        .accessibilityLabel(title(for: option))
                        .tag(option)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            if viewModel.speedOption == .custom {
                Slider(value: $viewModel.customSpeed, in: 1...150, step: 1) {
                    Text("drive.speed")
                }
                .padding(.horizontal)
            }
            if let speed = viewModel.speed {
                Text(String(format: "%g km/h", speed.kilometersPerHour))
                    .foregroundStyle(.secondary)
            }
            if let summary = routeSummary {
                Text(summary)
                    .font(.headline)
            }
            VStack(spacing: 4) {
                if let start = viewModel.start {
                    LabeledContent("drive.start") { Text(coordinatesText(start)) }
                }
                if let destination = viewModel.destination {
                    LabeledContent("drive.destination") { Text(coordinatesText(destination)) }
                }
            }
            .padding(.horizontal)
            if let errorText {
                Text(errorText)
                    .foregroundStyle(.red)
            }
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

    private var routeSummary: String? {
        guard let meters = viewModel.distanceInMeters,
              let seconds = viewModel.travelTime else { return nil }
        return "\(distanceText(meters)) · \(timeText(seconds))"
    }

    private func distanceText(_ meters: Double) -> String {
        let measurement = meters >= 1000
            ? Measurement(value: meters / 1000, unit: UnitLength.kilometers)
            : Measurement(value: meters, unit: UnitLength.meters)
        return measurement.formatted(
            .measurement(
                width: .abbreviated,
                usage: .asProvided,
                numberFormatStyle: .number.precision(.fractionLength(0...1))
            )
        )
    }

    private func timeText(_ seconds: TimeInterval) -> String {
        Duration.seconds(seconds).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }

    private func title(for option: DriveViewModel.SpeedOption) -> LocalizedStringKey {
        switch option {
        case .walking: "drive.speed.walk"
        case .cycling: "drive.speed.bike"
        case .driving: "drive.speed.drive"
        case .custom: "drive.speed.custom"
        }
    }

    private func icon(for option: DriveViewModel.SpeedOption) -> String {
        switch option {
        case .walking: "figure.walk"
        case .cycling: "bicycle"
        case .driving: "car"
        case .custom: "slider.horizontal.3"
        }
    }

    private var errorText: LocalizedStringKey? {
        switch viewModel.status {
        case .failure(.routeNotFound): "drive.error.routeNotFound"
        case .failure(.placeNotFound): "drive.error.placeNotFound"
        case .failure(.unexpected): "drive.error.unexpected"
        case .idle, .loading: nil
        }
    }

    private func coordinatesText(_ point: Coordinates) -> String {
        String(format: "%.5f, %.5f", point.latitude, point.longitude)
    }

    private var path: [CLLocationCoordinate2D] {
        (viewModel.route?.points ?? []).map {
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
        }
    }
}
