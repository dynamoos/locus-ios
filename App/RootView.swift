import Presentation
import SwiftUI

struct RootView: View {
    let teleportViewModel: TeleportViewModel
    let setupViewModel: SetupViewModel
    @State private var showsSetup = false
    @State private var showsLaunch = true

    var body: some View {
        ZStack {
            TeleportView(viewModel: teleportViewModel, onOpenSetup: { showsSetup = true })
                .sheet(isPresented: $showsSetup) {
                    SetupView(viewModel: setupViewModel)
                }
            if showsLaunch {
                LaunchOverlay { showsLaunch = false }
            }
        }
        .tint(Theme.violet)
    }
}
