import AppKit
import SwiftUI

final class PadPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
    override func cancelOperation(_ sender: Any?) { performClose(sender) }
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
            button.image = QuickPadIcon.menuBar()
            button.toolTip = "QuickPad"
            button.target = self
            button.action = #selector(togglePad)
        }
        let panel = PadPanel(contentRect: NSRect(x: 0, y: 0, width: 485, height: 565),
                             styleMask: [.borderless, .resizable],
                             backing: .buffered, defer: false)
        self.panel = panel
        panel.title = "QuickPad"
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isMovableByWindowBackground = false
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.level = .floating
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        panel.contentMinSize = NSSize(width: 360, height: 260)
        panel.delegate = self
        let hosting = NSHostingController(rootView: PadView(model: model))
        hosting.sizingOptions = []
        panel.contentViewController = hosting
        let width = UserDefaults.standard.double(forKey: "panel.v3.width")
        let height = UserDefaults.standard.double(forKey: "panel.v3.height")
        let size = width >= 360 && height >= 260 ? NSSize(width: width, height: height) : NSSize(width: 485, height: 565)
        panel.setContentSize(size)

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
        statusItem.button?.highlight(true)
        DispatchQueue.main.async { [weak self] in
            guard let self, self.panel.isVisible else { return }
            self.panel.makeFirstResponder(self.model.editor)
        }
    }
    private func hidePad() {
        model.recording = false
        panel.orderOut(nil)
        statusItem.button?.highlight(false)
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
        frame.origin.y = max(available.minY, min(anchor.minY - frame.height, available.maxY - frame.height))
        panel.setFrame(frame, display: false)
        updatePointer()
    }
    private func updatePointer() {
        guard let button = statusItem.button, let window = button.window else { return }
        let anchor = window.convertToScreen(button.convert(button.bounds, to: nil))
        model.pointerX = anchor.midX - panel.frame.minX
    }
    func windowDidResize(_ notification: Notification) {
        if panel.isVisible { updatePointer(); panel.invalidateShadow() }
    }
    func windowDidEndLiveResize(_ notification: Notification) {
        let size = panel.contentRect(forFrameRect: panel.frame).size
        UserDefaults.standard.set(Double(size.width), forKey: "panel.v3.width")
        UserDefaults.standard.set(Double(size.height), forKey: "panel.v3.height")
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
