import AppKit

enum ModifierKey: String, CaseIterable {
    case control, option, command, shift

    var flag: CGEventFlags {
        switch self {
        case .control: return .maskControl
        case .option: return .maskAlternate
        case .command: return .maskCommand
        case .shift: return .maskShift
        }
    }

    var title: String {
        switch self {
        case .control: return "⌃ Contrôle"
        case .option: return "⌥ Option"
        case .command: return "⌘ Commande"
        case .shift: return "⇧ Majuscule"
        }
    }
}

final class Settings {
    static let shared = Settings()

    private let defaults = UserDefaults.standard
    private let modifiersKey = "dragModifiers"
    private let enabledKey = "dragEnabled"

    private init() {
        defaults.register(defaults: [enabledKey: true, modifiersKey: [ModifierKey.option.rawValue]])
    }

    var modifiers: Set<ModifierKey> {
        get {
            let raw = defaults.stringArray(forKey: modifiersKey) ?? []
            return Set(raw.compactMap { ModifierKey(rawValue: $0) })
        }
        set { defaults.set(newValue.map(\.rawValue), forKey: modifiersKey) }
    }

    var enabled: Bool {
        get { defaults.bool(forKey: enabledKey) }
        set { defaults.set(newValue, forKey: enabledKey) }
    }

    var requiredFlags: CGEventFlags {
        modifiers.reduce(into: CGEventFlags()) { $0.insert($1.flag) }
    }
}
