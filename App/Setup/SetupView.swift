import Presentation
import SwiftUI

struct SetupView: View {
    let viewModel: SetupViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("setup.beforeStart") {
                    Text("setup.beforeStart.developerMode")
                    Text("setup.beforeStart.wifi")
                    Text("setup.beforeStart.vpn")
                }

                Section {
                    pairing
                } header: {
                    Text("setup.pairing")
                } footer: {
                    Text("setup.pairing.footer")
                }

                Section("setup.acknowledgements") {
                    DisclosureGroup("idevice") {
                        Text(verbatim: Self.ideviceLicense)
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("setup.title")
            .toolbar {
                Button("setup.done") { dismiss() }
            }
            .onDisappear { viewModel.cancel() }
            .onChange(of: viewModel.status) { _, status in
                if case .code(let code, _) = status {
                    PairingCodeNotifier.show(code)
                }
            }
        }
    }

    @ViewBuilder
    private var pairing: some View {
        switch viewModel.status {
        case .idle:
            Button("setup.pair") {
                PairingCodeNotifier.requestPermission()
                viewModel.start()
            }
        case .starting:
            ProgressView()
            cancelButton
        case .waiting(let hostName):
            Text("setup.waiting \(hostName)")
            cancelButton
        case .code(let code, let hostName):
            Text(code)
                .font(.largeTitle.monospacedDigit())
                .bold()
            Text("setup.typeCode \(hostName)")
            cancelButton
        case .paired:
            Label("setup.paired", systemImage: "checkmark.circle.fill")
            Button("setup.pairAgain") { viewModel.start() }
        case .failed:
            Label("setup.failed", systemImage: "exclamationmark.triangle.fill")
            Button("setup.tryAgain") { viewModel.start() }
        }
    }

    private var cancelButton: some View {
        Button("setup.cancel", role: .cancel) { viewModel.cancel() }
    }

    private static let ideviceLicense = Bundle.main
        .url(forResource: "idevice-LICENSE", withExtension: "txt")
        .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
}
