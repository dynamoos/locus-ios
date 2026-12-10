import SwiftUI

/// Copy of the launch screen that animates away to reveal the app.
struct LaunchOverlay: View {
    let onFinish: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pinScale: CGFloat = 1
    @State private var opacity: Double = 1

    var body: some View {
        ZStack {
            Color("LaunchBackground")
            ZStack {
                PinShape().fill(.white)
                Circle()
                    .fill(Color("LaunchBackground"))
                    .frame(width: 28, height: 28)
                    .offset(y: -12.6)
            }
            .frame(width: 72, height: 97.2)
            .scaleEffect(pinScale)
        }
        .ignoresSafeArea()
        .opacity(opacity)
        .allowsHitTesting(false)
        .task { await play() }
    }

    // The pin crouches and then springs out while the screen fades, revealing the map underneath.
    private func play() async {
        if !reduceMotion {
            withAnimation(.easeInOut(duration: 0.2)) { pinScale = 0.85 }
            try? await Task.sleep(for: .milliseconds(200))
            withAnimation(.easeIn(duration: 0.35)) { pinScale = 12 }
        }
        withAnimation(.easeOut(duration: 0.35)) { opacity = 0 }
        try? await Task.sleep(for: .milliseconds(350))
        onFinish()
    }
}
