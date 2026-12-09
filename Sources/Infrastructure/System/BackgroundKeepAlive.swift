#if os(iOS)
import AVFoundation
import CoreLocation
#endif

/// Keeps the app running in the background with silent audio and location updates.
@MainActor
public final class BackgroundKeepAlive {
    /// Activity that needs the app to keep running.
    public enum Reason: Hashable, Sendable {
        case simulatedLocation
        case pairing
    }

    private var reasons: Set<Reason> = []
    #if os(iOS)
    private let locationManager = CLLocationManager()
    private let silence = SilentAudio()
    private var interruptionObserver: (any NSObjectProtocol)?
    #endif

    public init() {
        #if os(iOS)
        locationManager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
        locationManager.pausesLocationUpdatesAutomatically = false
        #endif
    }

    public func begin(_ reason: Reason) {
        let wasIdle = reasons.isEmpty
        reasons.insert(reason)
        if wasIdle { start() }
    }

    public func end(_ reason: Reason) {
        guard reasons.remove(reason) != nil, reasons.isEmpty else { return }
        stop()
    }

    private func start() {
        #if os(iOS)
        silence.start()
        // A phone call stops the audio engine; it is restarted once the call ends.
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: nil
        ) { [silence] _ in
            silence.restartIfStopped()
        }
        if locationManager.authorizationStatus == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        }
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.showsBackgroundLocationIndicator = true
        locationManager.startUpdatingLocation()
        #endif
    }

    private func stop() {
        #if os(iOS)
        locationManager.stopUpdatingLocation()
        locationManager.allowsBackgroundLocationUpdates = false
        interruptionObserver.map(NotificationCenter.default.removeObserver)
        interruptionObserver = nil
        silence.stop()
        #endif
    }
}

#if os(iOS)
/// Silent audio loop that keeps the audio background mode active without being heard.
// Audio session calls can block, so all of them run on a private queue instead of the main thread.
// The engine is only touched on that queue.
private final class SilentAudio: @unchecked Sendable {
    private let queue = DispatchQueue(label: "locus.silent-audio", qos: .utility)
    private var engine: AVAudioEngine?

    func start() {
        queue.async { self.engine = Self.play() }
    }

    func stop() {
        queue.async {
            self.engine?.stop()
            self.engine = nil
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    func restartIfStopped() {
        queue.async {
            guard let engine = self.engine, !engine.isRunning else { return }
            engine.stop()
            self.engine = Self.play()
        }
    }

    private static func play() -> AVAudioEngine? {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            return nil
        }
        let engine = AVAudioEngine()
        let player = AVAudioPlayerNode()
        engine.attach(player)
        let format = engine.mainMixerNode.outputFormat(forBus: 0)
        engine.connect(player, to: engine.mainMixerNode, format: format)

        let frames = AVAudioFrameCount(max(format.sampleRate, 8000))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return nil }
        buffer.frameLength = frames
        do {
            try engine.start()
        } catch {
            return nil
        }
        player.scheduleBuffer(buffer, at: nil, options: .loops)
        player.play()
        return engine
    }
}
#endif
