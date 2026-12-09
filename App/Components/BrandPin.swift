import SwiftUI

/// Teardrop pin of the brand. The live pin is filled and sends out ripples.
struct BrandPin: View {
    let isLive: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var spreads = false

    var body: some View {
        ZStack(alignment: .bottom) {
            if isLive {
                ripple(delay: 0)
                ripple(delay: 0.9)
            }
            ZStack {
                PinShape().fill(isLive ? Theme.violet : Color(.systemBackground))
                PinShape().stroke(Theme.violet, lineWidth: isLive ? 0 : 3)
                Circle()
                    .fill(isLive ? Color.white : Theme.violet)
                    .frame(width: 14, height: 14)
                    .offset(y: -6)
            }
            .frame(width: 36, height: 48)
            .shadow(color: .black.opacity(0.25), radius: 4, y: 3)
        }
        .onAppear { spreads = true }
    }

    // Each ripple grows from the pin's tip and fades, like a landing mark.
    private func ripple(delay: Double) -> some View {
        Ellipse()
            .stroke(Theme.violet, lineWidth: 2)
            .frame(width: 96, height: 30)
            .scaleEffect(spreads && !reduceMotion ? 1 : 0.2)
            .opacity(spreads && !reduceMotion ? 0 : 0.8)
            .offset(y: 15)
            .animation(
                reduceMotion ? nil : .easeOut(duration: 1.8).repeatForever(autoreverses: false).delay(delay),
                value: spreads
            )
    }
}

/// Teardrop outline: round head on top, point at the bottom center.
struct PinShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        let head = CGPoint(x: rect.midX, y: rect.minY + h * 0.37)
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: rect.minX, y: head.y),
            control1: CGPoint(x: rect.minX + w * 0.35, y: rect.minY + h * 0.83),
            control2: CGPoint(x: rect.minX, y: rect.minY + h * 0.63)
        )
        path.addArc(center: head, radius: w / 2, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.minY + h * 0.63),
            control2: CGPoint(x: rect.minX + w * 0.65, y: rect.minY + h * 0.83)
        )
        path.closeSubpath()
        return path
    }
}
