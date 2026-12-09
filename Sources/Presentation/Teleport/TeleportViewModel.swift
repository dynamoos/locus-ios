import Application
import Domain
import Foundation
import Observation

/// State and actions of the teleport screen.
@MainActor
@Observable
public final class TeleportViewModel {
    public enum Status: Equatable {
        case idle, loading, success, cleared
        case failure(Failure)
    }

    public enum Failure: Equatable, Sendable {
        case notANumber
        case outOfRange
        case placeNotFound
        case searchUnavailable
        case deviceUnreachable
        case deviceNotPaired
        case unexpected
    }

    public var latitude = ""
    public var longitude = ""
    public var searchText = ""
    public private(set) var status: Status = .idle
    public private(set) var simulated: Coordinates?
    public private(set) var placeName: String?

    public var chosen: Coordinates? {
        guard let lat = Double(latitude), let lon = Double(longitude) else { return nil }
        return try? Coordinates(latitude: lat, longitude: lon)
    }

    private let setLocation: SetLocationHandler
    private let clearLocation: ClearLocationHandler
    private let searchPlace: SearchPlaceHandler
    private let getSimulatedLocation: GetSimulatedLocationHandler

    public init(
        setLocation: SetLocationHandler,
        clearLocation: ClearLocationHandler,
        searchPlace: SearchPlaceHandler,
        getSimulatedLocation: GetSimulatedLocationHandler
    ) {
        self.setLocation = setLocation
        self.clearLocation = clearLocation
        self.searchPlace = searchPlace
        self.getSimulatedLocation = getSimulatedLocation
    }

    public func restore() async {
        simulated = await getSimulatedLocation.execute()
    }

    public func choose(latitude: Double, longitude: Double) {
        placeName = nil
        self.latitude = String(format: "%.5f", latitude)
        self.longitude = String(format: "%.5f", longitude)
    }

    public func search() async {
        status = .loading
        do {
            let query = SearchPlaceQuery(query: searchText)
            guard let place = try await searchPlace.execute(query) else {
                status = .failure(.placeNotFound)
                return
            }
            choose(latitude: place.coordinates.latitude, longitude: place.coordinates.longitude)
            placeName = place.name
            status = .idle
        } catch PlaceSearchError.unavailable {
            status = .failure(.searchUnavailable)
        } catch {
            status = .failure(.unexpected)
        }
    }

    public func submit() async {
        guard let lat = Double(latitude), let lon = Double(longitude) else {
            status = .failure(.notANumber)
            return
        }
        status = .loading
        do {
            try await setLocation.execute(SetLocationCommand(latitude: lat, longitude: lon))
            simulated = chosen
            status = .success
        } catch is DomainError {
            status = .failure(.outOfRange)
        } catch {
            status = .failure(failure(for: error))
        }
    }

    public func clear() async {
        status = .loading
        do {
            try await clearLocation.execute()
            simulated = nil
            status = .cleared
        } catch {
            status = .failure(failure(for: error))
        }
    }

    public func dismissStatus() {
        guard status != .loading else { return }
        status = .idle
    }

    private func failure(for error: any Error) -> Failure {
        switch error {
        case LocationControllerError.unreachable: .deviceUnreachable
        case LocationControllerError.notPaired: .deviceNotPaired
        default: .unexpected
        }
    }
}
