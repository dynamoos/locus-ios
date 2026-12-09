import SwiftUI

/// Floating search pill. Each screen decides what to do on submit.
struct SearchBar: View {
    @Binding var text: String
    let onSubmit: () -> Void
    var onUse: (Double, Double) -> Void = { _, _ in }
    @State private var isShowingCoordinates = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.violet)
            TextField("search.placeholder", text: $text)
                .font(.body.weight(.medium))
                .submitLabel(.search)
                .onSubmit(onSubmit)
            Button {
                isShowingCoordinates = true
            } label: {
                Image(systemName: "number")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Theme.violet)
                    .frame(width: 38, height: 38)
                    .background(Theme.violetSoft, in: Circle())
            }
            .accessibilityLabel("coordinates.title")
        }
        .padding(.leading, 18)
        .padding(.trailing, 7)
        .frame(height: 52)
        .floatingSurface(Capsule())
        .sheet(isPresented: $isShowingCoordinates) {
            CoordinatesForm(onUse: onUse)
        }
    }
}
