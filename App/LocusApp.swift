import Presentation
import SwiftUI

@main
struct LocusApp: App {
    @State private var teleportViewModel: TeleportViewModel

    init() {
        let container = Container()
        _teleportViewModel = State(initialValue: container.makeTeleportViewModel())
    }

    var body: some Scene {
        WindowGroup {
            RootView(teleportViewModel: teleportViewModel)
        }
    }
}
