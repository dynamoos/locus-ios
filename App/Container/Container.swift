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
    let getSimulatedLocation: GetSimulatedLocationHandler

    init() {
        let pairingFile = URL.applicationSupportDirectory.appending(path: "pairing.plist")
        let keepAlive = BackgroundKeepAlive()
        let store = UserDefaultsSimulationStore()
        let controller = KeepAliveLocationController(
            RefreshingLocationController(DeviceLocationController(pairingFile: pairingFile)), keepAlive: keepAlive
        )
        let pairer = KeepAliveDevicePairer(IdevicePairer(pairingFile: pairingFile), keepAlive: keepAlive)

        self.setLocation = SetLocationHandler(controller: controller, store: store)
        self.clearLocation = ClearLocationHandler(controller: controller, store: store)
        self.getSimulatedLocation = GetSimulatedLocationHandler(store: store)
        self.searchPlace = SearchPlaceHandler(searcher: MapKitPlaceSearcher())
        self.pairDevice = PairDeviceHandler(pairer: pairer)
        self.checkPairing = CheckPairingHandler(pairer: pairer)
    }

    func makeTeleportViewModel() -> TeleportViewModel {
        TeleportViewModel(
            setLocation: setLocation,
            clearLocation: clearLocation,
            searchPlace: searchPlace,
            getSimulatedLocation: getSimulatedLocation
        )
    }

    func makeSetupViewModel() -> SetupViewModel {
        SetupViewModel(pairDevice: pairDevice, checkPairing: checkPairing)
    }
}
