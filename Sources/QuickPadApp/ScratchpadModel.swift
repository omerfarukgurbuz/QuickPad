import AppKit
import SwiftUI
import ServiceManagement

@MainActor
final class ScratchpadModel: ObservableObject {
    @Published var text: String = ""
    @Published var status = "Saved locally"
    @Published var copied = false
    @Published var pointerX: CGFloat = 350
    @Published var settings = false
    @Published var shortcut = Shortcut.load()
    @Published var shortcutMessage = ""
    @Published var recording = false
    @Published var loginEnabled = false
    @Published var loginMessage = ""
    weak var editor: NSTextView?
    var hotKey: HotKey?
    private var store: ScratchpadStore?
    private var loadFailed = false
    private var copyReset: DispatchWorkItem?

    init() {
        do {
            let store = try ScratchpadStore.standard()
            self.store = store
            text = try store.load()
        } catch {
            loadFailed = true
            status = "Cannot read local text"
        }
    }
    func save(_ value: String) {
        text = value
        guard !loadFailed, let store else { status = "Not saved: storage unavailable"; return }
        do { try store.save(value); status = "Saved locally" }
        catch { status = "Not saved: disk error" }
    }
    @discardableResult static func copy(_ text: String, to pasteboard: NSPasteboard = .general) -> Bool {
        pasteboard.clearContents()
        return pasteboard.setString(text, forType: .string)
    }
    func copyAll() { copySection(ScratchpadSections.plainText(text)) }
    func copySection(_ value: String) {
        guard Self.copy(value) else { status = "Could not copy text"; return }
        copyReset?.cancel()
        copied = true
        let reset = DispatchWorkItem { [weak self] in self?.copied = false }
        copyReset = reset
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: reset)
    }
    func clear() {
        guard let editor else { save(""); return }
        let range = NSRange(location: 0, length: (editor.string as NSString).length)
        guard range.length > 0 else { return }
        editor.breakUndoCoalescing()
        editor.setSelectedRange(range)
        editor.insertText("", replacementRange: range)
        editor.breakUndoCoalescing()
        editor.window?.makeFirstResponder(editor)
    }
    func configureShortcut(_ value: Shortcut) {
        recording = false
        guard hotKey?.register(value) == true else {
            shortcutMessage = "Shortcut unavailable. Choose another."
            return
        }
        shortcut = value
        value.save()
        shortcutMessage = ""
    }
    func refreshLogin() {
        let state = SMAppService.mainApp.status
        loginEnabled = state == .enabled || state == .requiresApproval
        loginMessage = state == .requiresApproval ? "Approval required in System Settings." : ""
    }
    func setLogin(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: "login.requested")
        do {
            if enabled {
                if SMAppService.mainApp.status != .enabled && SMAppService.mainApp.status != .requiresApproval {
                    try SMAppService.mainApp.register()
                }
            } else if SMAppService.mainApp.status != .notRegistered {
                try SMAppService.mainApp.unregister()
            }
            refreshLogin()
        } catch {
            refreshLogin()
            loginMessage = "Could not change Launch at Login. Check System Settings."
        }
    }
    func initializeLogin() {
        if UserDefaults.standard.object(forKey: "login.requested") == nil,
           Bundle.main.bundleURL.path.hasPrefix("/Applications/") || Bundle.main.bundleURL.path.hasPrefix(NSHomeDirectory() + "/Applications/") {
            setLogin(true)
        } else { refreshLogin() }
    }
}
