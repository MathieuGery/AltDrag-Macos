import ApplicationServices
import Foundation

/// Applies window geometry off the event-tap thread. Accessibility calls are synchronous
/// IPC round-trips, so only the latest requested frame is kept and sent.
final class WindowWriter {
    private struct Request {
        let window: AXUIElement
        var origin: CGPoint?
        var size: CGSize?
    }

    private let queue = DispatchQueue(label: "com.altdrag.window-writer", qos: .userInteractive)
    private let lock = NSLock()
    private var pending: Request?
    private var scheduled = false

    func submit(window: AXUIElement, origin: CGPoint? = nil, size: CGSize? = nil) {
        lock.lock()
        var request = Request(window: window, origin: origin, size: size)
        if let previous = pending, CFEqual(previous.window, window) {
            request.origin = origin ?? previous.origin
            request.size = size ?? previous.size
        }
        pending = request
        let shouldSchedule = !scheduled
        scheduled = true
        lock.unlock()

        if shouldSchedule {
            queue.async { self.drain() }
        }
    }

    private func drain() {
        while true {
            lock.lock()
            guard let request = pending else {
                scheduled = false
                lock.unlock()
                return
            }
            pending = nil
            lock.unlock()
            apply(request)
        }
    }

    private func apply(_ request: Request) {
        if var size = request.size, let value = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(request.window, kAXSizeAttribute as CFString, value)
        }
        if var origin = request.origin, let value = AXValueCreate(.cgPoint, &origin) {
            AXUIElementSetAttributeValue(request.window, kAXPositionAttribute as CFString, value)
        }
    }
}
