import SwiftUI

struct TeleportView: View {
    @Bindable var viewModel: TeleportViewModel

    var body: some View {
        VStack(spacing: 16) {
            TextField("Latitude", text: $viewModel.latitude)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numbersAndPunctuation)
            TextField("Longitude", text: $viewModel.longitude)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numbersAndPunctuation)

            Button("Set Location") {
                Task { await viewModel.submit() }
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.status == .loading)

            Text(statusText)
        }
        .padding()
    }

    private var statusText: String {
        switch viewModel.status {
        case .idle: ""
        case .loading: "Setting location…"
        case .success: "Location set"
        case .failure(.notANumber): "Enter valid numbers"
        case .failure(.outOfRange): "Out of range"
        case .failure(.unexpected): "Something went wrong"
        }
    }
}
