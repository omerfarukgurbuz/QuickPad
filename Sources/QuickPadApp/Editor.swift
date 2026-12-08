import AppKit
import SwiftUI

@MainActor
struct Editor: NSViewRepresentable {
    @ObservedObject var model: ScratchpadModel

    func makeCoordinator() -> Coordinator { Coordinator(model) }
    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSTextView.scrollableTextView()
        guard let text = scroll.documentView as? NSTextView else { return scroll }
        text.isRichText = false
        text.importsGraphics = false
        text.allowsUndo = true
        text.isAutomaticQuoteSubstitutionEnabled = false
        text.isAutomaticDashSubstitutionEnabled = false
        text.isAutomaticTextReplacementEnabled = false
        text.font = .systemFont(ofSize: 15)
        text.textColor = .textColor
        text.backgroundColor = .textBackgroundColor
        text.textContainerInset = NSSize(width: 9, height: 10)
        text.string = model.text
        text.delegate = context.coordinator
        text.setAccessibilityLabel("Scratchpad")
        scroll.borderType = .noBorder
        scroll.autohidesScrollers = true
        model.editor = text
        return scroll
    }
    func updateNSView(_ scroll: NSScrollView, context: Context) {
        guard let text = scroll.documentView as? NSTextView, text.string != model.text else { return }
        text.string = model.text
    }
    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
        let model: ScratchpadModel
        init(_ model: ScratchpadModel) { self.model = model }
        func textDidChange(_ notification: Notification) {
            guard let editor = notification.object as? NSTextView else { return }
            model.save(editor.string)
        }
    }
}
