import Application
import Domain
import Observation

/// State and actions of the setup screen.
@MainActor
@Observable
public final class SetupViewModel {
    public enum Status: Equatable, Sendable {
        case idle
        case starting
        case waiting(hostName: String)
        case code(String, hostName: String)
        case paired
        case failed
    }

    public private(set) var status: Status = .idle

    private let pairDevice: PairDeviceHandler
    private let checkPairing: CheckPairingHandler
    private var pairing: Task<Void, Never>?

    public init(pairDevice: PairDeviceHandler, checkPairing: CheckPairingHandler) {
        self.pairDevice = pairDevice
        self.checkPairing = checkPairing
    }

    public func refresh() async {
        let isPaired = await checkPairing.execute()
        // A pairing may have started while the check was running.
        if isPaired, pairing == nil, status == .idle {
            status = .paired
        }
    }

    public func start() {
        guard pairing == nil else { return }
        pairing = Task {
            await pair()
            pairing = nil
        }
    }

    public func cancel() {
        pairing?.cancel()
    }

    public func pair() async {
        status = .starting
        do {
            try await pairDevice.execute { [weak self] progress in
                Task { @MainActor in self?.show(progress) }
            }
            status = .paired
        } catch is CancellationError {
            status = .idle
        } catch {
            status = .failed
        }
    }

    // Progress comes from a background thread and may land after the pairing has ended.
    private func show(_ progress: PairingProgress) {
        switch (status, progress) {
        case (.starting, .advertised(let hostName)):
            status = .waiting(hostName: hostName)
        case (.waiting(let hostName), .code(let code)), (.code(_, let hostName), .code(let code)):
            status = .code(code, hostName: hostName)
        default:
            break
        }
    }
}
