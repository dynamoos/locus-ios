import Foundation
import Testing
import Domain
import Infrastructure

struct RefreshingLocationControllerTests {
    private actor CountingController: LocationController {
        private(set) var sets = 0

        func set(_ coordinates: Coordinates) async throws { sets += 1 }
        func clear() async throws {}
    }

    @Test func resendsTheLocationPeriodically() async throws {
        let base = CountingController()
        let controller = RefreshingLocationController(base, every: .milliseconds(10))

        try await controller.set(Coordinates(latitude: -12.06, longitude: -77.03))
        try await Task.sleep(for: .milliseconds(100))

        #expect(await base.sets > 2)
        try await controller.clear()
    }

    @Test func stopsResendingAfterClearing() async throws {
        let base = CountingController()
        let controller = RefreshingLocationController(base, every: .milliseconds(10))
        try await controller.set(Coordinates(latitude: -12.06, longitude: -77.03))

        try await controller.clear()
        let setsAfterClearing = await base.sets
        try await Task.sleep(for: .milliseconds(100))

        #expect(await base.sets == setsAfterClearing)
    }

    // Sends that already reached the device cannot be cancelled, like the real device calls.
    private actor SlowRecordingController: LocationController {
        private(set) var events: [String] = []

        func set(_ coordinates: Coordinates) async throws {
            await withCheckedContinuation { continuation in
                DispatchQueue.global().asyncAfter(deadline: .now() + 0.05) { continuation.resume() }
            }
            events.append("set")
        }

        func clear() async throws { events.append("clear") }
    }

    @Test func clearingWaitsForARefreshInProgress() async throws {
        let base = SlowRecordingController()
        let controller = RefreshingLocationController(base, every: .milliseconds(10))
        try await controller.set(Coordinates(latitude: -12.06, longitude: -77.03))
        try await Task.sleep(for: .milliseconds(30))

        try await controller.clear()
        try await Task.sleep(for: .milliseconds(100))

        #expect(await base.events.last == "clear")
    }
}
