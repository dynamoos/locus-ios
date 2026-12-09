import Presentation
import SwiftUI

struct RootView: View {
    let teleportViewModel: TeleportViewModel
    let driveViewModel: DriveViewModel

    var body: some View {
        TabView {
            TeleportView(viewModel: teleportViewModel)
                .tabItem { Label("tab.teleport", systemImage: "mappin.and.ellipse") }
            DriveView(viewModel: driveViewModel)
                .tabItem { Label("tab.drive", systemImage: "car") }
        }
    }
}
