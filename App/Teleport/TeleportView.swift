import CoreLocation
import MapKit
import Presentation
import SwiftUI

struct TeleportView: View {
    @Bindable var viewModel: TeleportViewModel
    let onOpenSetup: () -> Void
    @State private var camera: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var hasCentered = false
    @State private var recentersOnRealFix = false
    @State private var pending: LocationCard.Action?
    @State private var tracker = LocationTracker()

    var body: some View {
        LocationMap(pins: pins, user: userLocation, camera: $camera) { latitude, longitude in
            withAnimation(.snappy) {
                viewModel.choose(latitude: latitude, longitude: longitude)
            }
        }
        .safeAreaInset(edge: .top) {
            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    SearchBar(text: $viewModel.searchText, onSubmit: search, onUse: use)
                    CircleIconButton(systemImage: "gearshape", label: "root.setup", action: onOpenSetup)
                }
                HStack {
                    Spacer()
                    CircleIconButton(systemImage: "location.fill", label: "teleport.locateMe", action: locateMe)
                }
                if let toast {
                    StatusToast(text: toast.text, isProblem: toast.isProblem)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .safeAreaInset(edge: .bottom) {
            LocationCard(
                chosen: viewModel.chosen,
                placeName: viewModel.placeName,
                simulated: viewModel.simulated,
                pending: pending,
                onSet: setLocation,
                onBackToReal: backToReal
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .animation(.snappy, value: viewModel.status)
        .animation(.snappy, value: viewModel.simulated)
        .task(id: viewModel.status) { await dismissStatusLater() }
        .onAppear { tracker.start() }
        .task { await viewModel.restore() }
        .onChange(of: userLocation?.latitude) {
            // The first position centers the map, and so does the first real one after going back.
            guard !hasCentered || recentersOnRealFix, userLocation != nil else { return }
            hasCentered = true
            recentersOnRealFix = false
            locateMe()
        }
        .onDisappear { tracker.stop() }
    }

    private func search() {
        Task {
            await viewModel.search()
            if viewModel.status == .idle, let chosen = viewModel.chosen {
                withAnimation { camera = .centered(latitude: chosen.latitude, longitude: chosen.longitude) }
            }
        }
    }

    private func use(latitude: Double, longitude: Double) {
        viewModel.choose(latitude: latitude, longitude: longitude)
        if let chosen = viewModel.chosen {
            withAnimation { camera = .centered(latitude: chosen.latitude, longitude: chosen.longitude) }
        }
    }

    private func setLocation() {
        Task {
            pending = .set
            await viewModel.submit()
            pending = nil
        }
    }

    private func backToReal() {
        Task {
            pending = .backToReal
            await viewModel.clear()
            pending = nil
            // The camera moves when iOS reports the first real position.
            if viewModel.status == .cleared { recentersOnRealFix = true }
        }
    }

    private func locateMe() {
        guard let current = userLocation else { return }
        withAnimation { camera = .centered(latitude: current.latitude, longitude: current.longitude) }
    }

    private func dismissStatusLater() async {
        guard let toast else { return }
        try? await Task.sleep(for: .seconds(toast.isProblem ? 4.5 : 2.5))
        guard !Task.isCancelled else { return }
        withAnimation(.snappy) { viewModel.dismissStatus() }
    }

    // iOS can keep feeding this app the simulated point after it is cleared,
    // so only real positions count while nothing is being simulated.
    private var userLocation: CLLocationCoordinate2D? {
        viewModel.simulated == nil && tracker.isSimulated ? nil : tracker.current
    }

    private var pins: [MapPin] {
        var pins: [MapPin] = []
        if let simulated = viewModel.simulated {
            pins.append(MapPin(id: "simulated", latitude: simulated.latitude, longitude: simulated.longitude, isLive: true))
        }
        if let chosen = viewModel.chosen, chosen != viewModel.simulated {
            pins.append(MapPin(id: "chosen", latitude: chosen.latitude, longitude: chosen.longitude, isLive: false))
        }
        return pins
    }

    private var toast: (text: LocalizedStringKey, isProblem: Bool)? {
        switch viewModel.status {
        case .idle, .loading: nil
        case .success: ("teleport.status.success", false)
        case .cleared: ("teleport.status.cleared", false)
        case .failure(.notANumber): ("teleport.status.notANumber", true)
        case .failure(.outOfRange): ("teleport.status.outOfRange", true)
        case .failure(.placeNotFound): ("teleport.status.placeNotFound", true)
        case .failure(.searchUnavailable): ("teleport.status.searchUnavailable", true)
        case .failure(.deviceUnreachable): ("teleport.status.deviceUnreachable", true)
        case .failure(.deviceNotPaired): ("teleport.status.deviceNotPaired", true)
        case .failure(.unexpected): ("teleport.status.unexpected", true)
        }
    }
}
