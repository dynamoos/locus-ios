import Presentation
import SwiftUI

@main
struct LocusApp: App {
    @State private var teleportViewModel: TeleportViewModel
    @State private var setupViewModel: SetupViewModel

    init() {
        let container = Container()
        _teleportViewModel = State(initialValue: container.makeTeleportViewModel())
        _setupViewModel = State(initialValue: container.makeSetupViewModel())
    }

    var body: some Scene {
        WindowGroup {
            RootView(teleportViewModel: teleportViewModel, setupViewModel: setupViewModel)
        }
    }
}
