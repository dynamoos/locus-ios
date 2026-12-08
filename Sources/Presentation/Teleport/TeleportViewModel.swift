import Application
import Domain
import Foundation
import Observation

/// State and actions of the teleport screen.
@MainActor
@Observable
public final class TeleportViewModel {
    public enum Status: Equatable {
        case idle, loading, success
        case failure(Failure)
    }

    public enum Failure: Equatable {
        case notANumber
        case outOfRange
        case unexpected
    }

    public var latitude = ""
    public var longitude = ""
    public private(set) var status: Status = .idle

    private let setLocation: SetLocationHandler

    public var chosen: Coordinates? {
        guard let lat = Double(latitude), let lon = Double(longitude) else { return nil }
        return try? Coordinates(latitude: lat, longitude: lon)
    }

    public init(setLocation: SetLocationHandler) {
        self.setLocation = setLocation
    }

    public func choose(latitude: Double, longitude: Double) {
        self.latitude = String(format: "%.5f", latitude)
        self.longitude = String(format: "%.5f", longitude)
    }

    public func submit() async {
        guard let lat = Double(latitude), let lon = Double(longitude) else {
            status = .failure(.notANumber)
            return
        }
        status = .loading
        do {
            try await setLocation.execute(SetLocationCommand(latitude: lat, longitude: lon))
            status = .success
        } catch is DomainError {
            status = .failure(.outOfRange)
        } catch {
            status = .failure(.unexpected)
        }
    }
}
