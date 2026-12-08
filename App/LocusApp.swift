import Presentation
import SwiftUI

@main
struct LocusApp: App {
    @State private var viewModel = Container().makeTeleportViewModel()

    var body: some Scene {
        WindowGroup {
            TeleportView(viewModel: viewModel)
        }
    }
}
