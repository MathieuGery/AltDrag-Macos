import AppKit
import ApplicationServices

final class DragController {
    private static let relevantFlags: CGEventFlags = [.maskControl, .maskAlternate, .maskCommand, .maskShift]

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?

    private static let minimumSize = CGSize(width: 150, height: 100)

    private enum DragMode {
        case move, resize

        var mouseDown: CGEventType { self == .move ? .leftMouseDown : .rightMouseDown }
        var mouseDragged: CGEventType { self == .move ? .leftMouseDragged : .rightMouseDragged }
        var mouseUp: CGEventType { self == .move ? .leftMouseUp : .rightMouseUp }
    }

    private let writer = WindowWriter()
    private var dragging = false
    private var dragMode: DragMode = .move
    private var draggedWindow: AXUIElement?
    private var startMouse = CGPoint.zero
    private var startOrigin = CGPoint.zero
    private var startSize = CGSize.zero

    var isRunning: Bool { eventTap != nil }

    static var isAccessibilityTrusted: Bool {
        AXIsProcessTrusted()
    }

    static func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    @discardableResult
    func start() -> Bool {
        guard eventTap == nil else { return true }

        let mask: CGEventMask =
            (1 << CGEventType.leftMouseDown.rawValue) |
            (1 << CGEventType.leftMouseDragged.rawValue) |
            (1 << CGEventType.leftMouseUp.rawValue) |
            (1 << CGEventType.rightMouseDown.rawValue) |
            (1 << CGEventType.rightMouseDragged.rawValue) |
            (1 << CGEventType.rightMouseUp.rawValue)

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: dragEventCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            return false
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        eventTap = tap
        runLoopSource = source
        return true
    }

    func stop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        eventTap = nil
        runLoopSource = nil
        endDrag()
    }

    fileprivate func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        let passthrough = Unmanaged.passUnretained(event)

        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return passthrough

        case .leftMouseDown:
            return beginDrag(event, mode: .move) ? nil : passthrough

        case .rightMouseDown:
            return beginDrag(event, mode: .resize) ? nil : passthrough

        case .leftMouseDragged, .rightMouseDragged:
            guard dragging, let window = draggedWindow, type == dragMode.mouseDragged else {
                return passthrough
            }
            let deltaX = event.location.x - startMouse.x
            let deltaY = event.location.y - startMouse.y
            switch dragMode {
            case .move:
                writer.submit(window: window, origin: CGPoint(x: startOrigin.x + deltaX, y: startOrigin.y + deltaY))
            case .resize:
                writer.submit(window: window, size: CGSize(
                    width: max(Self.minimumSize.width, startSize.width + deltaX),
                    height: max(Self.minimumSize.height, startSize.height + deltaY)
                ))
            }
            return nil

        case .leftMouseUp, .rightMouseUp:
            guard dragging, type == dragMode.mouseUp else { return passthrough }
            endDrag()
            return nil

        default:
            return passthrough
        }
    }

    private func beginDrag(_ event: CGEvent, mode: DragMode) -> Bool {
        let required = Settings.shared.requiredFlags
        guard !required.isEmpty,
              event.flags.intersection(Self.relevantFlags) == required,
              let window = window(at: event.location),
              let origin = position(of: window),
              let size = size(of: window) else {
            return false
        }
        AXUIElementPerformAction(window, kAXRaiseAction as CFString)
        draggedWindow = window
        dragMode = mode
        startOrigin = origin
        startSize = size
        startMouse = event.location
        dragging = true
        return true
    }

    private func endDrag() {
        dragging = false
        draggedWindow = nil
    }

    private func window(at point: CGPoint) -> AXUIElement? {
        var element: AXUIElement?
        let error = AXUIElementCopyElementAtPosition(
            AXUIElementCreateSystemWide(), Float(point.x), Float(point.y), &element
        )
        guard error == .success, var current = element else { return nil }

        for _ in 0..<32 {
            if attribute(current, kAXRoleAttribute) as? String == kAXWindowRole as String {
                return current
            }
            guard let parent = attribute(current, kAXParentAttribute) else { return nil }
            current = parent as! AXUIElement
        }
        return nil
    }

    private func position(of window: AXUIElement) -> CGPoint? {
        guard let value = attribute(window, kAXPositionAttribute) else { return nil }
        var point = CGPoint.zero
        guard AXValueGetValue(value as! AXValue, .cgPoint, &point) else { return nil }
        return point
    }

    private func size(of window: AXUIElement) -> CGSize? {
        guard let value = attribute(window, kAXSizeAttribute) else { return nil }
        var size = CGSize.zero
        guard AXValueGetValue(value as! AXValue, .cgSize, &size) else { return nil }
        return size
    }

    private func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else { return nil }
        return value
    }
}

private func dragEventCallback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let userInfo else { return Unmanaged.passUnretained(event) }
    let controller = Unmanaged<DragController>.fromOpaque(userInfo).takeUnretainedValue()
    return controller.handle(type: type, event: event)
}
