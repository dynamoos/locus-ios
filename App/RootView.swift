import Presentation
import SwiftUI

struct RootView: View {
    let teleportViewModel: TeleportViewModel

    var body: some View {
        TeleportView(viewModel: teleportViewModel)
    }
}
