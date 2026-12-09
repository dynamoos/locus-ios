import Testing
import Application
import Domain
import os

struct PairDeviceHandlerTests {
    private struct StubPairer: DevicePairer {
        func isPaired() async -> Bool { true }

        func pair(onProgress: @escaping @Sendable (PairingProgress) -> Void) async throws {
            onProgress(.advertised(hostName: "Locus-AB12"))
            onProgress(.code("482913"))
        }
    }

    @Test func reportsEachPairingStep() async throws {
        let steps = OSAllocatedUnfairLock<[PairingProgress]>(initialState: [])

        try await PairDeviceHandler(pairer: StubPairer()).execute { step in
            steps.withLock { $0.append(step) }
        }

        #expect(steps.withLock { $0 } == [.advertised(hostName: "Locus-AB12"), .code("482913")])
    }
}
