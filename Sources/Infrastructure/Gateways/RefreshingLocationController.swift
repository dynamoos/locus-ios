import Domain

/// Location controller that re-sends the simulated location periodically.
public actor RefreshingLocationController: LocationController {
    private let base: any LocationController
    private let interval: Duration
    private var refresh: Task<Void, Never>?

    public init(_ base: any LocationController, every interval: Duration = .seconds(20)) {
        self.base = base
        self.interval = interval
    }

    public func set(_ coordinates: Coordinates) async throws {
        await stopRefreshing()
        try await base.set(coordinates)
        refresh = Task { [base, interval] in
            while !Task.isCancelled {
                try? await Task.sleep(for: interval)
                guard !Task.isCancelled else { return }
                // A failed refresh is retried on the next tick.
                try? await base.set(coordinates)
            }
        }
    }

    public func clear() async throws {
        await stopRefreshing()
        try await base.clear()
    }

    // A refresh already sent cannot be stopped, so it must land before the next command.
    private func stopRefreshing() async {
        let running = refresh
        refresh = nil
        running?.cancel()
        await running?.value
    }
}
