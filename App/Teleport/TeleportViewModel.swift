import Application
import Domain
import Observation

/// State and actions of the teleport screen.
@MainActor
@Observable
final class TeleportViewModel {
    enum Status: Equatable {
        case idle, loading, success
        case failure(Failure)
    }

    enum Failure: Equatable {
        case notANumber
        case outOfRange
        case unexpected
    }

    var latitude = ""
    var longitude = ""
    private(set) var status: Status = .idle

    private let setLocation: SetLocation

    init(setLocation: SetLocation) {
        self.setLocation = setLocation
    }

    func submit() async {
        guard let lat = Double(latitude), let lon = Double(longitude) else {
            status = .failure(.notANumber)
            return
        }
        status = .loading
        do {
            try await setLocation.execute(latitude: lat, longitude: lon)
            status = .success
        } catch is DomainError {
            status = .failure(.outOfRange)
        } catch {
            status = .failure(.unexpected)
        }
    }
}
