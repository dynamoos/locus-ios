import Testing
import Application
import Domain

struct CheckPairingHandlerTests {
    private struct StubPairer: DevicePairer {
        let paired: Bool

        func isPaired() async -> Bool { paired }
        func pair(onProgress: @escaping @Sendable (PairingProgress) -> Void) async throws {}
    }

    @Test(arguments: [true, false])
    func tellsWhetherTheDeviceIsPaired(paired: Bool) async {
        let handler = CheckPairingHandler(pairer: StubPairer(paired: paired))

        #expect(await handler.execute() == paired)
    }
}
