import Presentation
import SwiftUI

struct RootView: View {
    let teleportViewModel: TeleportViewModel
    let setupViewModel: SetupViewModel
    @State private var showsSetup = false

    var body: some View {
        TeleportView(viewModel: teleportViewModel, onOpenSetup: { showsSetup = true })
            .sheet(isPresented: $showsSetup) {
                SetupView(viewModel: setupViewModel)
            }
            .tint(Theme.violet)
    }
}
