import Foundation
import Network

/// Finds the port of the device's remote pairing service through Bonjour.
enum RemotePairingPortFinder {
    /// Returns the port, or nil if the service does not answer in time.
    static func find(timeout: TimeInterval = 4) async -> UInt16? {
        await withCheckedContinuation { continuation in
            PortSearch(continuation).start(timeout: timeout)
        }
    }
}

// All state is touched only on `queue`.
private final class PortSearch: @unchecked Sendable {
    private let queue = DispatchQueue(label: "locus.port-search")
    private let parameters: NWParameters
    private let browser: NWBrowser
    private var connection: NWConnection?
    private var services: [NWBrowser.Result] = []
    private var continuation: CheckedContinuation<UInt16?, Never>?

    init(_ continuation: CheckedContinuation<UInt16?, Never>) {
        self.continuation = continuation
        parameters = .tcp
        parameters.includePeerToPeer = true
        browser = NWBrowser(for: .bonjour(type: "_remotepairing._tcp", domain: "local."), using: parameters)
    }

    // The browser's handlers keep this search alive until `finish` releases them.
    func start(timeout: TimeInterval) {
        browser.browseResultsChangedHandler = { results, _ in self.update(results) }
        browser.stateUpdateHandler = { state in
            if case .failed = state { self.finish(nil) }
        }
        browser.start(queue: queue)
        // Other Apple devices on the network publish the same service, so a non-local copy
        // is only trusted when it is the only one, after the browse window ends.
        queue.asyncAfter(deadline: .now() + timeout / 2) {
            if self.connection == nil, self.services.count == 1 { self.connect(to: self.services[0]) }
        }
        queue.asyncAfter(deadline: .now() + timeout) { self.finish(nil) }
    }

    private func update(_ results: Set<NWBrowser.Result>) {
        services = results.filter {
            if case .service = $0.endpoint { true } else { false }
        }
        // The copy of the service that lives on this phone is reachable through loopback.
        if let local = services.first(where: { $0.interfaces.contains { $0.type == .loopback } }) {
            connect(to: local)
        }
    }

    private func connect(to chosen: NWBrowser.Result) {
        guard connection == nil, continuation != nil else { return }
        let connection = NWConnection(to: chosen.endpoint, using: parameters)
        self.connection = connection
        connection.stateUpdateHandler = { state in
            switch state {
            case .ready:
                if case let .hostPort(_, port)? = self.connection?.currentPath?.remoteEndpoint {
                    self.finish(port.rawValue)
                } else {
                    self.finish(nil)
                }
            case .failed, .cancelled:
                self.finish(nil)
            default:
                break
            }
        }
        connection.start(queue: queue)
    }

    private func finish(_ port: UInt16?) {
        guard let continuation else { return }
        self.continuation = nil
        browser.browseResultsChangedHandler = nil
        browser.stateUpdateHandler = nil
        browser.cancel()
        connection?.stateUpdateHandler = nil
        connection?.cancel()
        continuation.resume(returning: port)
    }
}
