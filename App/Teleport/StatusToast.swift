import SwiftUI

/// Short-lived message about the last action, shown under the search bar.
struct StatusToast: View {
    let text: LocalizedStringKey
    let isProblem: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: isProblem ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(isProblem ? Theme.warning : Theme.live)
            Text(text)
                .font(.subheadline.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .floatingSurface(Capsule())
    }
}
