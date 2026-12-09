import Foundation

/// Listening socket that waits for the device to connect and can be cancelled from another thread.
final class PairingListener {
    let port: UInt16
    private let socket: Int32
    private let wakeRead: Int32
    private let wakeWrite: Int32

    /// Opens a listening socket on a free port.
    ///
    /// - Throws: If the socket cannot be opened.
    init() throws {
        socket = try Self.openSocket()
        port = Self.port(of: socket)
        var wake: [Int32] = [0, 0]
        guard port != 0, pipe(&wake) == 0 else {
            close(socket)
            throw POSIXError(.EIO)
        }
        wakeRead = wake[0]
        wakeWrite = wake[1]
    }

    deinit {
        close(socket)
        close(wakeRead)
        close(wakeWrite)
    }

    /// Blocks until the device connects and returns the connection, which the caller must close.
    ///
    /// - Throws: `CancellationError` if cancelled, or a `POSIXError` if the socket fails.
    func waitForDevice() throws -> Int32 {
        while true {
            // Waits on the socket and on the wake pipe, so `cancel()` can interrupt it.
            var events = [
                pollfd(fd: socket, events: Int16(POLLIN), revents: 0),
                pollfd(fd: wakeRead, events: Int16(POLLIN), revents: 0),
            ]
            guard poll(&events, 2, -1) >= 0 else {
                if errno == EINTR { continue }
                throw Self.lastError()
            }
            if events[1].revents != 0 { throw CancellationError() }

            let connection = accept(socket, nil, nil)
            if connection >= 0 {
                Self.prepare(connection)
                return connection
            }
            if [EINTR, ECONNABORTED, EAGAIN].contains(errno) { continue }
            throw Self.lastError()
        }
    }

    /// Stops waiting for the device.
    func cancel() {
        var byte: UInt8 = 1
        _ = write(wakeWrite, &byte, 1)
    }

    private static func openSocket() throws -> Int32 {
        let socket = Darwin.socket(AF_INET, SOCK_STREAM, 0)
        guard socket >= 0 else { throw lastError() }
        var reuse: Int32 = 1
        setsockopt(socket, SOL_SOCKET, SO_REUSEADDR, &reuse, socklen_t(MemoryLayout<Int32>.size))
        _ = fcntl(socket, F_SETFL, fcntl(socket, F_GETFL) | O_NONBLOCK)

        // Port 0 lets the system pick any free port.
        var address = sockaddr_in()
        address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        address.sin_family = sa_family_t(AF_INET)
        address.sin_addr = in_addr(s_addr: INADDR_ANY)
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(socket, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard bound == 0, listen(socket, 1) == 0 else {
            let error = lastError()
            close(socket)
            throw error
        }
        return socket
    }

    // Accepted sockets inherit non-blocking mode, but idevice expects a blocking one.
    // A peer reset must surface as an error, not as a SIGPIPE that kills the app.
    private static func prepare(_ connection: Int32) {
        _ = fcntl(connection, F_SETFL, fcntl(connection, F_GETFL) & ~O_NONBLOCK)
        var noSignal: Int32 = 1
        setsockopt(connection, SOL_SOCKET, SO_NOSIGPIPE, &noSignal, socklen_t(MemoryLayout<Int32>.size))
    }

    private static func port(of socket: Int32) -> UInt16 {
        var address = sockaddr_in()
        var length = socklen_t(MemoryLayout<sockaddr_in>.size)
        let result = withUnsafeMutablePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                getsockname(socket, $0, &length)
            }
        }
        return result == 0 ? UInt16(bigEndian: address.sin_port) : 0
    }

    private static func lastError() -> POSIXError {
        POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
    }
}
