import Domain
import SwiftUI

/// Bottom card with the chosen destination and the actions on it.
struct LocationCard: View {
    enum Action { case set, backToReal }

    let chosen: Coordinates?
    let placeName: String?
    let simulated: Coordinates?
    let pending: Action?
    let onSet: () -> Void
    let onBackToReal: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if simulated != nil {
                liveBadge
            }
            VStack(alignment: .leading, spacing: 6) {
                title
                    .font(Theme.display(22))
                    .lineLimit(2)
                if let coordinates = chosen ?? simulated {
                    Text(verbatim: Self.format(coordinates))
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                } else {
                    Text("teleport.pickHint")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            if canSet || simulated != nil {
                VStack(spacing: 10) {
                    if canSet {
                        Button(action: onSet) {
                            label("teleport.setLocation", isPending: pending == .set)
                        }
                        .buttonStyle(.primary)
                    }
                    if simulated != nil {
                        Button(action: onBackToReal) {
                            label("teleport.backToReal", isPending: pending == .backToReal)
                        }
                        .buttonStyle(.secondary)
                    }
                }
                .disabled(pending != nil)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .floatingSurface(RoundedRectangle(cornerRadius: 28))
    }

    private var canSet: Bool {
        guard let chosen else { return false }
        return chosen != simulated
    }

    private var title: Text {
        if let placeName, chosen != nil { return Text(verbatim: placeName) }
        if chosen != nil { return Text("teleport.chosenSpot") }
        if simulated != nil { return Text("teleport.simulatedSpot") }
        return Text("teleport.pickTitle")
    }

    private var liveBadge: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Theme.live)
                .frame(width: 8, height: 8)
            Text("teleport.simulating")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.violet)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Theme.violetSoft, in: Capsule())
    }

    @ViewBuilder
    private func label(_ text: LocalizedStringKey, isPending: Bool) -> some View {
        if isPending {
            ProgressView()
        } else {
            Text(text)
        }
    }

    private static func format(_ coordinates: Coordinates) -> String {
        String(format: "%.5f, %.5f", coordinates.latitude, coordinates.longitude)
    }
}
