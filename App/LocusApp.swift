import Presentation
import SwiftUI

@main
struct LocusApp: App {
    @State private var teleportViewModel: TeleportViewModel
    @State private var driveViewModel: DriveViewModel

    init() {
        let container = Container()
        _teleportViewModel = State(initialValue: container.makeTeleportViewModel())
        _driveViewModel = State(initialValue: container.makeDriveViewModel())
    }

    var body: some Scene {
        WindowGroup {
            RootView(teleportViewModel: teleportViewModel, driveViewModel: driveViewModel)
        }
    }
}
