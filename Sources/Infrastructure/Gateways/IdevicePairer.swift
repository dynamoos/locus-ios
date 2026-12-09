import Domain
import Foundation

/// Device pairer that presents this app as a developer host through idevice.
public struct IdevicePairer: DevicePairer {
    private let pairingFile: URL

    public init(pairingFile: URL) {
        self.pairingFile = pairingFile
    }

    public func isPaired() async -> Bool {
        FileManager.default.fileExists(atPath: pairingFile.path)
    }

    public func pair(onProgress: @escaping @Sendable (PairingProgress) -> Void) async throws {
        let session: PairingSession
        do {
            session = try await PairingSession.start(hostName: Self.makeHostName())
        } catch {
            throw DevicePairingError.failed
        }
        onProgress(.advertised(hostName: session.hostName))
        do {
            try await complete(session, onProgress: onProgress)
        } catch {
            await session.stopAdvertising()
            throw error
        }
        await session.stopAdvertising()
    }

    private func complete(
        _ session: PairingSession, onProgress: @escaping @Sendable (PairingProgress) -> Void
    ) async throws {
        let pairingFile = self.pairingFile
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
                // The handshake blocks for as long as the user takes, so it gets its own thread.
                let thread = Thread {
                    do {
                        let pairing = try session.complete { onProgress(.code($0)) }
                        try FileManager.default.createDirectory(
                            at: pairingFile.deletingLastPathComponent(), withIntermediateDirectories: true
                        )
                        try pairing.write(to: pairingFile)
                        continuation.resume()
                    } catch is CancellationError {
                        continuation.resume(throwing: CancellationError())
                    } catch {
                        continuation.resume(throwing: DevicePairingError.failed)
                    }
                }
                thread.qualityOfService = .utility
                thread.start()
            }
        } onCancel: {
            session.cancel()
        }
    }

    private static func makeHostName() -> String {
        let symbols = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        return "Locus-" + String((0..<4).compactMap { _ in symbols.randomElement() })
    }
}
