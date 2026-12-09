import Foundation

/// Bonjour announcement that lets Settings find this app as a pairable host.
@MainActor
final class BonjourAdvertisement {
    private let service: NetService

    init(name: String, txtRecords: [String: Data], port: UInt16) {
        service = NetService(domain: "", type: "_remotepairing-pairable-host._tcp.", name: name, port: Int32(port))
        service.setTXTRecord(NetService.data(fromTXTRecord: txtRecords))
        service.publish()
    }

    func stop() {
        service.stop()
    }
}
