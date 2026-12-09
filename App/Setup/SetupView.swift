import Presentation
import SwiftUI

struct SetupView: View {
    let viewModel: SetupViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    header
                    steps
                    PairingCard(viewModel: viewModel)
                    acknowledgements
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.primary)
                            .frame(width: 32, height: 32)
                            .background(Color(.secondarySystemBackground), in: Circle())
                    }
                    .accessibilityLabel("setup.done")
                }
            }
            .task { await viewModel.refresh() }
            .onDisappear { viewModel.cancel() }
            .onChange(of: viewModel.status) { _, status in
                if case .code(let code, _) = status {
                    PairingCodeNotifier.show(code)
                }
            }
        }
        .tint(Theme.violet)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("setup.title")
                .font(Theme.display(32, relativeTo: .largeTitle))
            Text("setup.subtitle")
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("setup.beforeStart")
                .font(.title3.weight(.semibold))
            StepRow(number: 1, systemImage: "hammer.fill", text: "setup.beforeStart.developerMode")
            StepRow(number: 2, systemImage: "wifi", text: "setup.beforeStart.wifi")
            StepRow(number: 3, systemImage: "network.badge.shield.half.filled", text: "setup.beforeStart.vpn")
        }
    }

    private var acknowledgements: some View {
        DisclosureGroup {
            Text(verbatim: Self.ideviceLicense)
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 8)
        } label: {
            Text("setup.acknowledgements")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }

    private static let ideviceLicense = Bundle.main
        .url(forResource: "idevice-LICENSE", withExtension: "txt")
        .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
}

/// One step the user does before pairing; the number shows the order.
private struct StepRow: View {
    let number: Int
    let systemImage: String
    let text: LocalizedStringKey

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack(alignment: .bottomTrailing) {
                Image(systemName: systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.violet)
                    .frame(width: 46, height: 46)
                    .background(Theme.violetSoft, in: RoundedRectangle(cornerRadius: 14))
                Text(verbatim: "\(number)")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 18, height: 18)
                    .background(Theme.violet, in: Circle())
                    .offset(x: 5, y: 5)
            }
            Text(text)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
    }
}

/// Card that walks the user through pairing, one state at a time.
private struct PairingCard: View {
    let viewModel: SetupViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("setup.pairing")
                .font(.title3.weight(.semibold))
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Color(.separator), lineWidth: 1))
        .shadow(color: .black.opacity(0.06), radius: 14, y: 4)
        .animation(.snappy, value: viewModel.status)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.status {
        case .idle:
            Text("setup.pairing.footer")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Button("setup.pair") {
                PairingCodeNotifier.requestPermission()
                viewModel.start()
            }
            .buttonStyle(.primary)
        case .starting:
            ProgressView()
                .frame(maxWidth: .infinity, minHeight: 54)
            cancelButton
        case .waiting(let hostName):
            HStack(alignment: .top, spacing: 12) {
                ProgressView()
                Text("setup.waiting \(hostName)")
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            }
            cancelButton
        case .code(let code, let hostName):
            CodeDigits(code: code)
            Text("setup.typeCode \(hostName)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            cancelButton
        case .paired:
            result("setup.paired", systemImage: "checkmark.seal.fill", color: Theme.live)
            Button("setup.pairAgain") { viewModel.start() }
                .buttonStyle(.secondary)
        case .failed:
            result("setup.failed", systemImage: "exclamationmark.triangle.fill", color: Theme.warning)
            Button("setup.tryAgain") { viewModel.start() }
                .buttonStyle(.primary)
        }
    }

    private var cancelButton: some View {
        Button("setup.cancel") { viewModel.cancel() }
            .buttonStyle(.secondary)
    }

    private func result(_ text: LocalizedStringKey, systemImage: String, color: Color) -> some View {
        Label {
            Text(text).font(.body.weight(.semibold))
        } icon: {
            Image(systemName: systemImage).foregroundStyle(color)
        }
    }
}

/// Pairing code split into boxes, easy to read while typing it in Settings.
private struct CodeDigits: View {
    let code: String

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Array(code.enumerated()), id: \.offset) { _, digit in
                Text(String(digit))
                    .font(Theme.display(28, relativeTo: .title))
                    .frame(maxWidth: 48, minHeight: 58)
                    .background(Theme.violetSoft, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: code))
    }
}
