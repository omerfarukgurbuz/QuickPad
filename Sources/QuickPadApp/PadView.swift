import SwiftUI
import AppKit

@MainActor
struct PadView: View {
    @ObservedObject var model: ScratchpadModel
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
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
        .padding(12)
        .frame(minWidth: 360, minHeight: 250)
        .padding(.top, 10)
        .background {
            let shape = PadBubble(pointerX: model.pointerX)
            shape.fill(Color(nsColor: .windowBackgroundColor))
            shape.stroke(Color(nsColor: .separatorColor).opacity(0.6), lineWidth: 0.5)
        }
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
            Link("Privacy Policy", destination: URL(string: "https://github.com/omerfarukgurbuz/QuickPad/blob/main/PRIVACY.md")!)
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

private struct PadBubble: Shape {
    let pointerX: CGFloat
    func path(in rect: CGRect) -> Path {
        let r: CGFloat = 12
        let top: CGFloat = 10
        let half: CGFloat = 9
        let x = min(max(pointerX, r + half + 1), rect.width - r - half - 1)
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: r, y: top))
        p.addLine(to: CGPoint(x: x - half, y: top))
        p.addLine(to: CGPoint(x: x, y: 0.5))
        p.addLine(to: CGPoint(x: x + half, y: top))
        p.addLine(to: CGPoint(x: w - r, y: top))
        p.addQuadCurve(to: CGPoint(x: w, y: top + r), control: CGPoint(x: w, y: top))
        p.addLine(to: CGPoint(x: w, y: h - r))
        p.addQuadCurve(to: CGPoint(x: w - r, y: h), control: CGPoint(x: w, y: h))
        p.addLine(to: CGPoint(x: r, y: h))
        p.addQuadCurve(to: CGPoint(x: 0, y: h - r), control: CGPoint(x: 0, y: h))
        p.addLine(to: CGPoint(x: 0, y: top + r))
        p.addQuadCurve(to: CGPoint(x: r, y: top), control: CGPoint(x: 0, y: top))
        p.closeSubpath()
        return p
    }
}
