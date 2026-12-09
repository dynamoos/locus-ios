import SwiftUI

/// Search field shared by the screens. Each screen decides what to do on submit.
struct SearchBar: View {
    @Binding var text: String
    let onSubmit: () -> Void
    var onUse: (Double, Double) -> Void = { _, _ in }
    @State private var isShowingCoordinates = false

    var body: some View {
        HStack {
            TextField("search.placeholder", text: $text)
                .textFieldStyle(.roundedBorder)
                .submitLabel(.search)
                .onSubmit(onSubmit)
            Button {
                isShowingCoordinates = true
            } label: {
                Image(systemName: "number")
            }
        }
        .sheet(isPresented: $isShowingCoordinates) {
            CoordinatesForm(onUse: onUse)
        }
    }
}
