import AppKit
import Carbon

struct Shortcut: Equatable {
    var keyCode: UInt32
    var modifiers: UInt32
    var label: String

    static let initial = Shortcut(keyCode: UInt32(kVK_ANSI_N),
                                  modifiers: UInt32(cmdKey | optionKey), label: "⌥⌘N")
    static func load() -> Shortcut {
        let defaults = UserDefaults.standard
        guard let label = defaults.string(forKey: "shortcut.label") else { return .initial }
        return Shortcut(keyCode: UInt32(defaults.integer(forKey: "shortcut.key")),
                        modifiers: UInt32(defaults.integer(forKey: "shortcut.modifiers")), label: label)
    }
    func save() {
        let defaults = UserDefaults.standard
        defaults.set(Int(keyCode), forKey: "shortcut.key")
        defaults.set(Int(modifiers), forKey: "shortcut.modifiers")
        defaults.set(label, forKey: "shortcut.label")
    }
    static func from(_ event: NSEvent) -> Shortcut? {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard flags.contains(.command) || flags.contains(.control) || flags.contains(.option) else { return nil }
        guard ![kVK_Escape, kVK_Tab, kVK_Return, kVK_Delete].contains(Int(event.keyCode)),
              let char = event.charactersIgnoringModifiers, !char.isEmpty,
              char.unicodeScalars.allSatisfy({ !CharacterSet.controlCharacters.contains($0) && $0.value < 0xF700 }) else { return nil }
        var mods: UInt32 = 0
        var label = ""
        if flags.contains(.control) { mods |= UInt32(controlKey); label += "⌃" }
        if flags.contains(.option) { mods |= UInt32(optionKey); label += "⌥" }
        if flags.contains(.shift) { mods |= UInt32(shiftKey); label += "⇧" }
        if flags.contains(.command) { mods |= UInt32(cmdKey); label += "⌘" }
        return Shortcut(keyCode: UInt32(event.keyCode), modifiers: mods,
                        label: label + (char == " " ? "Space" : char.uppercased()))
    }
}

final class HotKey {
    private var ref: EventHotKeyRef?
    private var handler: EventHandlerRef?
    private var current: Shortcut?
    private var nextID: UInt32 = 0
    private let action: () -> Void

    init(action: @escaping () -> Void) {
        self.action = action
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                 eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, data in
            guard let data else { return OSStatus(eventNotHandledErr) }
            let owner = Unmanaged<HotKey>.fromOpaque(data).takeUnretainedValue()
            DispatchQueue.main.async { owner.action() }
            return noErr
        }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), &handler)
    }
    @discardableResult func register(_ shortcut: Shortcut) -> Bool {
        guard handler != nil else { return false }
        if shortcut == current, ref != nil { return true }
        var replacement: EventHotKeyRef?
        nextID &+= 1
        let id = EventHotKeyID(signature: OSType(0x51504144), id: nextID)
        let status = RegisterEventHotKey(shortcut.keyCode, shortcut.modifiers, id,
                                         GetApplicationEventTarget(), 0, &replacement)
        guard status == noErr, let replacement else { return false }
        if let ref { UnregisterEventHotKey(ref) }
        ref = replacement
        current = shortcut
        return true
    }
    deinit {
        if let ref { UnregisterEventHotKey(ref) }
        if let handler { RemoveEventHandler(handler) }
    }
}
