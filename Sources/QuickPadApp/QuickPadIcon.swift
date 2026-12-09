import AppKit

@MainActor
enum QuickPadIcon {
    static func menuBar() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
            NSColor.black.setStroke()
            let outline = NSBezierPath(roundedRect: rect.insetBy(dx: 1.6, dy: 1.6), xRadius: 3.6, yRadius: 3.6)
            outline.lineWidth = 1.35
            outline.stroke()
            drawLines(in: rect, color: .black, thickness: 1.35)
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "QuickPad"
        return image
    }

    static func drawLines(in rect: NSRect, color: NSColor, thickness: CGFloat) {
        color.setStroke()
        for (offset, length) in [(0.65, 0.44), (0.50, 0.44), (0.35, 0.28)] {
            let line = NSBezierPath()
            let y = rect.minY + rect.height * offset
            let x = rect.minX + rect.width * 0.28
            line.move(to: NSPoint(x: x, y: y))
            line.line(to: NSPoint(x: x + rect.width * length, y: y))
            line.lineWidth = thickness
            line.lineCapStyle = .round
            line.stroke()
        }
    }

    static func appIconPNG() -> Data? {
        let size = 1024
        guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
                                            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = context
        let canvas = NSRect(x: 0, y: 0, width: size, height: size)
        NSColor.clear.setFill()
        canvas.fill(using: .copy)
        let tile = canvas.insetBy(dx: 100, dy: 100)
        NSColor(srgbRed: 0.23, green: 0.27, blue: 0.48, alpha: 1).setFill()
        NSBezierPath(roundedRect: tile, xRadius: 185, yRadius: 185).fill()
        drawLines(in: tile, color: .white, thickness: 56)
        context.flushGraphics()
        return bitmap.representation(using: .png, properties: [:])
    }
}
