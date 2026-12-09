import Testing
import Application
import Domain
import Presentation
import os

@MainActor
struct SetupViewModelTests {
    private struct StubPairer: DevicePairer {
        var steps: [PairingProgress] = []
        var failure: (any Error)?
        var waitsUntilCancelled = false
        var paired = false

        func isPaired() async -> Bool { paired }

        func pair(onProgress: @escaping @Sendable (PairingProgress) -> Void) async throws {
            steps.forEach(onProgress)
            if waitsUntilCancelled { try await Task.sleep(for: .seconds(60)) }
            if let failure { throw failure }
        }
    }

    private struct LatePairer: DevicePairer {
        let saved: OSAllocatedUnfairLock<(@Sendable (PairingProgress) -> Void)?>

        func isPaired() async -> Bool { false }

        func pair(onProgress: @escaping @Sendable (PairingProgress) -> Void) async throws {
            saved.withLock { $0 = onProgress }
        }
    }

    private func makeViewModel(_ pairer: StubPairer) -> SetupViewModel {
        SetupViewModel(pairDevice: PairDeviceHandler(pairer: pairer), checkPairing: CheckPairingHandler(pairer: pairer))
    }

    // Progress hops to the main actor, so give it a chance to arrive.
    private func settle() async {
        for _ in 0..<100 { await Task.yield() }
    }

    @Test func showsTheHostNameAndCodeWhileWaiting() async {
        let viewModel = makeViewModel(StubPairer(
            steps: [.advertised(hostName: "Locus-AB12"), .code("482913")], waitsUntilCancelled: true
        ))

        viewModel.start()
        await settle()

        #expect(viewModel.status == .code("482913", hostName: "Locus-AB12"))
        viewModel.cancel()
    }

    @Test func cancellingReturnsToIdle() async {
        let viewModel = makeViewModel(StubPairer(
            steps: [.advertised(hostName: "Locus-AB12")], waitsUntilCancelled: true
        ))
        viewModel.start()
        await settle()

        viewModel.cancel()
        await settle()

        #expect(viewModel.status == .idle)
    }

    @Test func finishesPaired() async {
        let viewModel = makeViewModel(StubPairer(steps: [.advertised(hostName: "Locus-AB12"), .code("482913")]))

        await viewModel.pair()
        await settle()

        #expect(viewModel.status == .paired)
    }

    @Test func ignoresProgressThatArrivesAfterPairing() async {
        let saved = OSAllocatedUnfairLock<(@Sendable (PairingProgress) -> Void)?>(initialState: nil)
        let pairer = LatePairer(saved: saved)
        let viewModel = SetupViewModel(pairDevice: PairDeviceHandler(pairer: pairer), checkPairing: CheckPairingHandler(pairer: pairer))
        await viewModel.pair()

        saved.withLock { $0 }?(.code("482913"))
        await settle()

        #expect(viewModel.status == .paired)
    }

    @Test func failureAsksToTryAgain() async {
        let viewModel = makeViewModel(StubPairer(failure: DevicePairingError.failed))

        await viewModel.pair()

        #expect(viewModel.status == .failed)
    }

    @Test func showsPairedWhenAPairingIsAlreadySaved() async {
        let viewModel = makeViewModel(StubPairer(paired: true))

        await viewModel.refresh()

        #expect(viewModel.status == .paired)
    }

    @Test func staysIdleWhenNothingIsPaired() async {
        let viewModel = makeViewModel(StubPairer(paired: false))

        await viewModel.refresh()

        #expect(viewModel.status == .idle)
    }

    @Test func refreshDoesNotInterruptAPairingInProgress() async {
        let viewModel = makeViewModel(StubPairer(
            steps: [.advertised(hostName: "Locus-AB12")], waitsUntilCancelled: true, paired: true
        ))
        viewModel.start()
        await settle()

        await viewModel.refresh()

        #expect(viewModel.status == .waiting(hostName: "Locus-AB12"))
        viewModel.cancel()
    }
}
