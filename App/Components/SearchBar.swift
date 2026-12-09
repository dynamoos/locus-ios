import SwiftUI

/// Search field shared by the screens. Each screen decides what to do on submit.
struct SearchBar: View {
    @Binding var text: String
    let onSubmit: () -> Void

    var body: some View {
        TextField("search.placeholder", text: $text)
            .textFieldStyle(.roundedBorder)
            .submitLabel(.search)
            .onSubmit(onSubmit)
    }
}
