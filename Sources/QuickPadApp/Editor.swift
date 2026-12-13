import AppKit
import SwiftUI

@MainActor
struct Editor: NSViewRepresentable {
    @ObservedObject var model: ScratchpadModel

    func makeCoordinator() -> Coordinator { Coordinator(model) }

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSScrollView()
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.borderType = .noBorder
        scroll.drawsBackground = false

        let text = SectionTextView(frame: NSRect(origin: .zero, size: scroll.contentSize))
        text.isRichText = false
        text.importsGraphics = false
        text.allowsUndo = true
        text.isAutomaticQuoteSubstitutionEnabled = false
        text.isAutomaticDashSubstitutionEnabled = false
        text.isAutomaticTextReplacementEnabled = false
        text.font = .systemFont(ofSize: 15)
        text.textColor = .textColor
        text.backgroundColor = .textBackgroundColor
        text.textContainerInset = NSSize(width: 9, height: 12)
        text.isVerticallyResizable = true
        text.isHorizontallyResizable = false
        text.autoresizingMask = [.width]
        text.minSize = NSSize(width: 0, height: scroll.contentSize.height)
        text.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        text.textContainer?.containerSize = NSSize(width: scroll.contentSize.width, height: CGFloat.greatestFiniteMagnitude)
        text.textContainer?.widthTracksTextView = true
        text.delegate = context.coordinator
        text.layoutManager?.delegate = context.coordinator
        text.setAccessibilityLabel("Scratchpad")
        text.onCopySection = { [weak model] value in model?.copySection(value) }
        scroll.documentView = text
        text.string = model.text
        text.refreshSections()
        model.editor = text
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        guard let text = scroll.documentView as? SectionTextView, text.string != model.text else { return }
        text.string = model.text
        text.refreshSections()
    }

    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate, NSLayoutManagerDelegate {
        let model: ScratchpadModel
        init(_ model: ScratchpadModel) { self.model = model }

        func textDidChange(_ notification: Notification) {
            guard let editor = notification.object as? SectionTextView, !editor.isFormatting else { return }
            editor.refreshSections()
            model.save(editor.string)
        }

        // Keep the structural marker in the original text for persistence and undo,
        // but give its glyphs zero visible width in the editor.
        func layoutManager(_ layoutManager: NSLayoutManager,
                           shouldGenerateGlyphs glyphs: UnsafePointer<CGGlyph>,
                           properties props: UnsafePointer<NSLayoutManager.GlyphProperty>,
                           characterIndexes charIndexes: UnsafePointer<Int>,
                           font: NSFont,
                           forGlyphRange glyphRange: NSRange) -> Int {
            guard let storage = layoutManager.textStorage else { return 0 }
            var properties = Array(UnsafeBufferPointer(start: props, count: glyphRange.length))
            var changed = false
            for index in properties.indices {
                if storage.attribute(.sectionMarker, at: charIndexes[index], effectiveRange: nil) != nil {
                    properties[index].insert(.null)
                    changed = true
                }
            }
            guard changed else { return 0 }
            properties.withUnsafeBufferPointer { buffer in
                guard let base = buffer.baseAddress else { return }
                layoutManager.setGlyphs(glyphs, properties: base, characterIndexes: charIndexes,
                                        font: font, forGlyphRange: glyphRange)
            }
            return glyphRange.length
        }
    }
}

private extension NSAttributedString.Key {
    static let sectionMarker = NSAttributedString.Key("QuickPad.sectionMarker")
}

@MainActor
private final class SectionTextView: NSTextView {
    var onCopySection: ((String) -> Void)?
    private(set) var isFormatting = false
    private var sections: [ScratchpadSections.Section] = []
    private var controls: [(copy: NSButton, delete: NSButton)] = []

    private var bodyFont: NSFont { .systemFont(ofSize: 15) }
    private var headingFont: NSFont { .systemFont(ofSize: 21, weight: .bold) }
    private let indentation: CGFloat = 16
    private let actionsWidth: CGFloat = 58

    func refreshSections() {
        guard !isFormatting, let storage = textStorage else { return }
        isFormatting = true
        defer { isFormatting = false }
        let lines = ScratchpadSections.lines(in: string)
        sections = ScratchpadSections.sections(in: string)
        var inSection = false
        storage.beginEditing()
        let fullRange = NSRange(location: 0, length: storage.length)
        if fullRange.length > 0 {
            storage.setAttributes([.font: bodyFont, .foregroundColor: NSColor.textColor], range: fullRange)
        }
        for line in lines {
            if line.isHeading { inSection = true }
            let style = NSMutableParagraphStyle()
            style.lineSpacing = 3
            if line.isHeading {
                style.paragraphSpacingBefore = line.range.location == 0 ? 0 : 18
                style.paragraphSpacing = 4
                style.tailIndent = -actionsWidth
            } else if inSection {
                style.firstLineHeadIndent = indentation
                style.headIndent = indentation
            }
            storage.addAttributes([.font: line.isHeading ? headingFont : bodyFont,
                                   .foregroundColor: NSColor.textColor,
                                   .paragraphStyle: style], range: line.range)
            if line.isHeading {
                storage.addAttribute(.sectionMarker, value: true,
                                     range: NSRange(location: line.range.location, length: 2))
            }
        }
        storage.endEditing()
        if fullRange.length > 0 {
            layoutManager?.invalidateGlyphs(forCharacterRange: fullRange, changeInLength: 0, actualCharacterRange: nil)
        }

        // Reuse native, accessible buttons; no controls are stored in the notes.
        while controls.count > sections.count {
            let pair = controls.removeLast()
            pair.copy.removeFromSuperview()
            pair.delete.removeFromSuperview()
        }
        while controls.count < sections.count {
            let copy = makeButton(symbol: "doc.on.doc", label: "Copy section", action: #selector(copySection(_:)))
            let delete = makeButton(symbol: "trash", label: "Delete section", action: #selector(deleteSection(_:)))
            addSubview(copy)
            addSubview(delete)
            controls.append((copy, delete))
        }
        for (index, pair) in controls.enumerated() {
            pair.copy.tag = index
            pair.delete.tag = index
        }
        needsLayout = true
        needsDisplay = true
    }

    private func makeButton(symbol: String, label: String, action: Selector) -> NSButton {
        let button = NSButton(image: NSImage(systemSymbolName: symbol, accessibilityDescription: label) ?? NSImage(),
                              target: self, action: action)
        button.isBordered = false
        button.imagePosition = .imageOnly
        button.contentTintColor = .secondaryLabelColor
        button.toolTip = label
        button.setAccessibilityLabel(label)
        return button
    }

    private func lineRect(at character: Int) -> NSRect? {
        guard let manager = layoutManager, let container = textContainer,
              character >= 0, character < (string as NSString).length else { return nil }
        manager.ensureLayout(for: container)
        let glyph = manager.glyphIndexForCharacter(at: character)
        guard glyph < manager.numberOfGlyphs else { return nil }
        return manager.lineFragmentUsedRect(forGlyphAt: glyph, effectiveRange: nil)
            .offsetBy(dx: textContainerOrigin.x, dy: textContainerOrigin.y)
    }

    private var leftEdge: CGFloat {
        textContainerOrigin.x + (textContainer?.lineFragmentPadding ?? 0)
    }

    private var rightEdge: CGFloat {
        bounds.width - textContainerOrigin.x - (textContainer?.lineFragmentPadding ?? 0)
    }

    override func layout() {
        super.layout()
        for (index, section) in sections.enumerated() {
            guard index < controls.count else { continue }
            let pair = controls[index]
            guard let rect = lineRect(at: section.heading.range.location) else {
                pair.copy.isHidden = true
                pair.delete.isHidden = true
                continue
            }
            pair.copy.isHidden = false
            pair.delete.isHidden = false
            let y = rect.midY - 11
            pair.copy.frame = NSRect(x: rightEdge - 48, y: y, width: 22, height: 22)
            pair.delete.frame = NSRect(x: rightEdge - 22, y: y, width: 22, height: 22)
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        guard !sections.isEmpty, let manager = layoutManager, let container = textContainer else { return }
        manager.ensureLayout(for: container)
        NSColor.separatorColor.withAlphaComponent(0.8).setStroke()
        let path = NSBezierPath()
        path.lineWidth = 1
        let dash: [CGFloat] = [5, 4]
        dash.withUnsafeBufferPointer { buffer in
            path.setLineDash(buffer.baseAddress, count: buffer.count, phase: 0)
        }
        func addDivider(at y: CGFloat) {
            guard y >= dirtyRect.minY - 1, y <= dirtyRect.maxY + 1, rightEdge > leftEdge else { return }
            path.move(to: NSPoint(x: leftEdge, y: y))
            path.line(to: NSPoint(x: rightEdge, y: y))
        }
        for section in sections.dropFirst() {
            if let rect = lineRect(at: section.heading.range.location) {
                addDivider(at: rect.minY - 8)
            }
        }
        let length = (string as NSString).length
        if length > 0, let rect = lineRect(at: length - 1) {
            let extra = manager.extraLineFragmentRect
            let bottom = manager.extraLineFragmentTextContainer === container && !extra.isEmpty
                ? max(rect.maxY, extra.maxY + textContainerOrigin.y) : rect.maxY
            addDivider(at: bottom + 5)
        }
        path.stroke()
    }

    @objc private func copySection(_ sender: NSButton) {
        guard sections.indices.contains(sender.tag) else { return }
        onCopySection?(ScratchpadSections.copyText(for: sections[sender.tag], in: string))
        window?.makeFirstResponder(self)
    }

    @objc private func deleteSection(_ sender: NSButton) {
        guard sections.indices.contains(sender.tag) else { return }
        let range = sections[sender.tag].range
        breakUndoCoalescing()
        window?.makeFirstResponder(self)
        setSelectedRange(range)
        insertText("", replacementRange: range)
        breakUndoCoalescing()
    }
}
