import Presentation
import SwiftUI

struct RootView: View {
    let teleportViewModel: TeleportViewModel
    let setupViewModel: SetupViewModel
    @State private var showsSetup = false

    var body: some View {
        NavigationStack {
            TeleportView(viewModel: teleportViewModel)
                .toolbar {
                    Button("root.setup", systemImage: "gearshape") { showsSetup = true }
                }
        }
        .sheet(isPresented: $showsSetup) {
            SetupView(viewModel: setupViewModel)
        }
    }
}
