import SwiftUI
import AppKit

@MainActor
struct PadView: View {
    @ObservedObject var model: ScratchpadModel
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(model.settings ? "Settings" : "QuickPad")
                    .font(.headline)
                Spacer()
                Button {
                    model.settings.toggle()
                    model.recording = false
                    if model.settings {
                        model.editor?.window?.makeFirstResponder(nil)
                        model.refreshLogin()
                    }
                    else { DispatchQueue.main.async { model.editor?.window?.makeFirstResponder(model.editor) } }
                } label: {
                    Image(systemName: model.settings ? "chevron.backward" : "gearshape")
                        .font(.system(size: 15))
                }
                .buttonStyle(.borderless)
                .help(model.settings ? "Back to scratchpad" : "Settings")
                .accessibilityLabel(model.settings ? "Back to scratchpad" : "Settings")
            }
            ZStack {
                VStack(spacing: 10) {
                    Editor(model: model)
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(Color(nsColor: .separatorColor), lineWidth: 0.5))
                    HStack(spacing: 10) {
                        if model.copied {
                            Label("Copied to Clipboard", systemImage: "checkmark.circle.fill")
                                .foregroundStyle(.secondary)
                        } else {
                            Text(model.status).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 4)
                        Button { model.clear() } label: { Label("Clear", systemImage: "trash") }
                            .disabled(model.text.isEmpty)
                        Button { model.copyAll() } label: { Label("Copy All", systemImage: "doc.on.doc") }
                            .disabled(model.text.isEmpty)
                    }
                    .font(.system(size: 12))
                    .controlSize(.regular)
                }
                .opacity(model.settings ? 0 : 1)
                .allowsHitTesting(!model.settings)
                .accessibilityHidden(model.settings)
                if model.settings { settingsView }
            }
        }
        .padding(14)
        .frame(minWidth: 360, minHeight: 250)
    }
    private var settingsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Global Shortcut", systemImage: "keyboard")
                Spacer()
                Button(model.recording ? "Press shortcut…" : model.shortcut.label) {
                    model.recording.toggle()
                    model.shortcutMessage = ""
                }
                Button("Reset") { model.configureShortcut(.initial) }
            }
            if !model.shortcutMessage.isEmpty {
                Text(model.shortcutMessage).font(.caption).foregroundStyle(.secondary)
            }
            Divider()
            Toggle(isOn: Binding(get: { model.loginEnabled }, set: { model.setLogin($0) })) {
                Label("Launch at Login", systemImage: "power")
            }
            .toggleStyle(.switch)
            if !model.loginMessage.isEmpty {
                Text(model.loginMessage).font(.caption).foregroundStyle(.secondary)
            }
            Divider()
            HStack {
                Text("QuickPad 1.0.0").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("Quit QuickPad") { NSApp.terminate(nil) }
            }
            Spacer()
        }
        .padding(4)
    }
}
