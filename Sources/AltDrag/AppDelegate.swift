import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let dragController = DragController()
    private var retryTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.image = NSImage(
            systemSymbolName: "arrow.up.and.down.and.arrow.left.and.right",
            accessibilityDescription: "AltDrag"
        )
        statusItem.button?.toolTip = "AltDrag"

        if !DragController.isAccessibilityTrusted {
            DragController.requestAccessibilityPermission()
        }

        applyState()

        // The permission can be granted after launch: retry starting the event tap periodically.
        retryTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            self?.applyState()
        }
    }

    private func applyState() {
        if Settings.shared.enabled, DragController.isAccessibilityTrusted {
            dragController.start()
        } else {
            dragController.stop()
        }
        rebuildMenu()
    }

    private func rebuildMenu() {
        let menu = NSMenu()

        let status: String
        if !DragController.isAccessibilityTrusted {
            status = "Autorisation d'accessibilité requise"
        } else if !Settings.shared.enabled {
            status = "Désactivé"
        } else if Settings.shared.modifiers.isEmpty {
            status = "Aucune touche définie"
        } else {
            status = "Actif"
        }
        let statusLine = NSMenuItem(title: status, action: nil, keyEquivalent: "")
        statusLine.isEnabled = false
        menu.addItem(statusLine)
        menu.addItem(.separator())

        let header = NSMenuItem(title: "Touches à maintenir (combinaison)", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)

        for key in ModifierKey.allCases {
            let item = NSMenuItem(title: key.title, action: #selector(toggleModifier(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = key.rawValue
            item.state = Settings.shared.modifiers.contains(key) ? .on : .off
            menu.addItem(item)
        }
        menu.addItem(.separator())

        let enabledItem = NSMenuItem(title: "Activé", action: #selector(toggleEnabled), keyEquivalent: "")
        enabledItem.target = self
        enabledItem.state = Settings.shared.enabled ? .on : .off
        menu.addItem(enabledItem)

        let settingsItem = NSMenuItem(
            title: "Ouvrir les réglages d'accessibilité…",
            action: #selector(openAccessibilitySettings),
            keyEquivalent: ""
        )
        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quitter AltDrag", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))

        statusItem.menu = menu
    }

    @objc private func toggleModifier(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String, let key = ModifierKey(rawValue: raw) else { return }
        var modifiers = Settings.shared.modifiers
        if modifiers.contains(key) {
            modifiers.remove(key)
        } else {
            modifiers.insert(key)
        }
        Settings.shared.modifiers = modifiers
        applyState()
    }

    @objc private func toggleEnabled() {
        Settings.shared.enabled.toggle()
        applyState()
    }

    @objc private func openAccessibilitySettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }
}
