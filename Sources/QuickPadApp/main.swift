import AppKit
import SwiftUI

final class PadPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
    override func cancelOperation(_ sender: Any?) { orderOut(nil) }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let model = ScratchpadModel()
    private var statusItem: NSStatusItem!
    private var panel: PadPanel!
    private var monitor: Any?
    private var outsideMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        configureMenu()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            let image = NSImage(systemSymbolName: "note.text", accessibilityDescription: "QuickPad")
            image?.isTemplate = true
            button.image = image
            button.toolTip = "QuickPad"
            button.target = self
            button.action = #selector(togglePad)
        }
        let panel = PadPanel(contentRect: NSRect(x: 0, y: 0, width: 470, height: 340),
                             styleMask: [.titled, .closable, .resizable, .fullSizeContentView, .utilityWindow],
                             backing: .buffered, defer: false)
        self.panel = panel
        panel.title = "QuickPad"
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.level = .floating
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        panel.minSize = NSSize(width: 360, height: 270)
        panel.delegate = self
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.standardWindowButton(.zoomButton)?.isHidden = true
        panel.standardWindowButton(.closeButton)?.isHidden = true
        panel.contentViewController = NSHostingController(rootView: PadView(model: model))
        let width = UserDefaults.standard.double(forKey: "panel.width")
        let height = UserDefaults.standard.double(forKey: "panel.height")
        if width >= 360, height >= 270 { panel.setContentSize(NSSize(width: width, height: height)) }

        model.hotKey = HotKey { [weak self] in self?.togglePad() }
        if model.hotKey?.register(model.shortcut) != true { model.shortcutMessage = "Shortcut unavailable. Choose another." }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, self.panel.isVisible, self.panel.isKeyWindow else { return event }
            if self.model.recording {
                if event.keyCode == 53 { self.model.recording = false }
                else if let shortcut = Shortcut.from(event) { self.model.configureShortcut(shortcut) }
                else { self.model.shortcutMessage = "Use Command, Option or Control with a key." }
                return nil
            }
            if event.keyCode == 53 { self.hidePad(); return nil }
            return event
        }
        outsideMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            guard let self, self.panel.isVisible else { return }
            if self.statusItem.button?.window?.frame.contains(NSEvent.mouseLocation) == true { return }
            self.hidePad()
        }
        model.initializeLogin()
    }
    func applicationDidBecomeActive(_ notification: Notification) { model.refreshLogin() }
    @objc private func togglePad() {
        if panel.isVisible { hidePad(); return }
        model.settings = false
        model.recording = false
        positionPanel()
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
        DispatchQueue.main.async { [weak self] in
            guard let self, self.panel.isVisible else { return }
            self.panel.makeFirstResponder(self.model.editor)
        }
    }
    private func hidePad() {
        model.recording = false
        panel.orderOut(nil)
    }
    private func positionPanel() {
        guard let button = statusItem.button, let window = button.window,
              let screen = window.screen ?? NSScreen.main else { panel.center(); return }
        let anchor = window.convertToScreen(button.convert(button.bounds, to: nil))
        let available = screen.visibleFrame
        var frame = panel.frame
        frame.size.width = min(frame.width, available.width)
        frame.size.height = min(frame.height, available.height)
        frame.origin.x = max(available.minX, min(anchor.midX - frame.width / 2, available.maxX - frame.width))
        frame.origin.y = max(available.minY, min(anchor.minY - frame.height - 4, available.maxY - frame.height))
        panel.setFrame(frame, display: false)
    }
    func windowDidEndLiveResize(_ notification: Notification) {
        let size = panel.contentRect(forFrameRect: panel.frame).size
        UserDefaults.standard.set(Double(size.width), forKey: "panel.width")
        UserDefaults.standard.set(Double(size.height), forKey: "panel.height")
    }
    func windowShouldClose(_ sender: NSWindow) -> Bool { hidePad(); return false }
    func applicationWillTerminate(_ notification: Notification) {
        if let monitor { NSEvent.removeMonitor(monitor) }
        if let outsideMonitor { NSEvent.removeMonitor(outsideMonitor) }
    }
    private func configureMenu() {
        let main = NSMenu()
        let app = NSMenuItem(); main.addItem(app)
        app.submenu = NSMenu(title: "QuickPad")
        app.submenu?.addItem(withTitle: "Quit QuickPad", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let edit = NSMenuItem(); main.addItem(edit)
        let menu = NSMenu(title: "Edit"); edit.submenu = menu
        menu.addItem(withTitle: "Undo", action: Selector("undo:"), keyEquivalent: "z")
        let redo = menu.addItem(withTitle: "Redo", action: Selector("redo:"), keyEquivalent: "z")
        redo.keyEquivalentModifierMask = [.command, .shift]
        menu.addItem(.separator())
        menu.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        menu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        menu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        menu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        NSApp.mainMenu = main
    }
}

MainActor.assumeIsolated {
    if CommandLine.arguments.contains("--self-test") {
        let pasteboard = NSPasteboard.withUniqueName()
        let text = "QuickPad • İstanbul\nline 2"
        let passed = ScratchpadModel.copy(text, to: pasteboard) && pasteboard.string(forType: .string) == text
        pasteboard.releaseGlobally()
        print(passed ? "Clipboard round-trip passed" : "Clipboard round-trip failed")
        exit(passed ? 0 : 1)
    }
    let application = NSApplication.shared
    let delegate = AppDelegate()
    application.delegate = delegate
    application.run()
}
