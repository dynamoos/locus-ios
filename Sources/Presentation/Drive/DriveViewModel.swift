import Application
import Domain
import Foundation
import Observation

/// State and actions of the drive screen.
@MainActor
@Observable
public final class DriveViewModel {
    public enum Status: Equatable {
        case idle, loading
        case failure(Failure)
    }

    public enum Failure: Equatable {
        case routeNotFound
        case unexpected
    }

    public enum SpeedOption: CaseIterable, Equatable, Sendable {
        case walking, cycling, driving, custom
    }

    public var speedOption: SpeedOption = .walking
    public var customSpeedText = ""
    public private(set) var start: Coordinates?
    public private(set) var destination: Coordinates?
    public private(set) var route: Route?
    public private(set) var status: Status = .idle

    public var speed: Speed? {
        switch speedOption {
        case .walking: return Speed.walking
        case .cycling: return Speed.cycling
        case .driving: return Speed.driving
        case .custom:
            guard let value = Double(customSpeedText) else { return nil }
            return try? Speed(kilometersPerHour: value)
        }
    }

    public var distanceInMeters: Double? {
        route?.distanceInMeters
    }

    public var travelTime: TimeInterval? {
        guard let route, let speed else { return nil }
        return route.travelTime(at: speed)
    }

    private let findRoute: FindRouteHandler

    public init(findRoute: FindRouteHandler) {
        self.findRoute = findRoute
    }

    public func choose(latitude: Double, longitude: Double) async {
        guard let point = try? Coordinates(latitude: latitude, longitude: longitude) else { return }
        if start == nil {
            start = point
        } else if destination == nil {
            destination = point
            await loadRoute()
        } else {
            start = point
            destination = nil
            route = nil
            status = .idle
        }
    }

    public func clear() {
        start = nil
        destination = nil
        route = nil
        status = .idle
    }

    private func loadRoute() async {
        guard let start, let destination else { return }
        status = .loading
        do {
            let command = FindRouteCommand(
                startLatitude: start.latitude,
                startLongitude: start.longitude,
                destinationLatitude: destination.latitude,
                destinationLongitude: destination.longitude
            )
            let found = try await findRoute.execute(command)
            guard self.start == start, self.destination == destination else { return }
            route = found
            status = found == nil ? .failure(.routeNotFound) : .idle
        } catch {
            guard self.start == start, self.destination == destination else { return }
            status = .failure(.unexpected)
        }
    }
}
