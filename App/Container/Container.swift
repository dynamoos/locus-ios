import Application
import Foundation
import Infrastructure
import Presentation

/// Composition root that wires use cases to their adapters.
@MainActor
struct Container {
    let setLocation: SetLocationHandler
    let clearLocation: ClearLocationHandler
    let searchPlace: SearchPlaceHandler
    let pairDevice: PairDeviceHandler
    let checkPairing: CheckPairingHandler

    init() {
        let pairingFile = URL.applicationSupportDirectory.appending(path: "pairing.plist")
        let keepAlive = BackgroundKeepAlive()
        let controller = KeepAliveLocationController(
            RefreshingLocationController(DeviceLocationController(pairingFile: pairingFile)), keepAlive: keepAlive
        )
        let pairer = KeepAliveDevicePairer(IdevicePairer(pairingFile: pairingFile), keepAlive: keepAlive)

        self.setLocation = SetLocationHandler(controller: controller)
        self.clearLocation = ClearLocationHandler(controller: controller)
        self.searchPlace = SearchPlaceHandler(searcher: MapKitPlaceSearcher())
        self.pairDevice = PairDeviceHandler(pairer: pairer)
        self.checkPairing = CheckPairingHandler(pairer: pairer)
    }

    func makeTeleportViewModel() -> TeleportViewModel {
        TeleportViewModel(
            setLocation: setLocation,
            clearLocation: clearLocation,
            searchPlace: searchPlace
        )
    }

    func makeSetupViewModel() -> SetupViewModel {
        SetupViewModel(pairDevice: pairDevice, checkPairing: checkPairing)
    }
}
