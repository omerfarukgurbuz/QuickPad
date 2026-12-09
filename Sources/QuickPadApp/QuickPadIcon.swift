import AppKit

// Native vector rendering of Assets/quickpad-logo.svg and quickpad-menubar.svg.
// Coordinates use the original SVG view boxes, so no SVG runtime is required.
@MainActor
enum QuickPadIcon {
    private static func color(_ hex: UInt32) -> CGColor {
        NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255,
                green: CGFloat((hex >> 8) & 255) / 255,
                blue: CGFloat(hex & 255) / 255, alpha: 1).cgColor
    }

    private static func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: x, y: y)
    }

    private static func line(_ path: CGMutablePath, _ x: CGFloat, _ y: CGFloat) {
        path.addLine(to: point(x, y))
    }

    private static func quad(_ path: CGMutablePath, _ cx: CGFloat, _ cy: CGFloat, _ x: CGFloat, _ y: CGFloat) {
        path.addQuadCurve(to: point(x, y), control: point(cx, cy))
    }

    private static func gradient(_ context: CGContext, _ path: CGPath,
                                 _ first: UInt32, _ last: UInt32, _ endX: CGFloat) {
        let bounds = path.boundingBoxOfPath
        guard let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                                       colors: [color(first), color(last)] as CFArray,
                                       locations: [0, 1]) else { return }
        context.saveGState()
        context.addPath(path)
        context.clip()
        context.drawLinearGradient(gradient, start: point(bounds.minX, bounds.minY),
                                   end: point(bounds.minX + bounds.width * endX, bounds.maxY),
                                   options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        context.restoreGState()
    }

    static func menuBar() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.saveGState()
            defer { context.restoreGState() }
            context.translateBy(x: rect.minX, y: rect.maxY)
            context.scaleBy(x: rect.width / 24, y: -rect.height / 24)
            context.setStrokeColor(color(0x000000))
            context.setFillColor(color(0x000000))
            context.setLineWidth(1.8)
            context.setLineCap(CGLineCap.round)
            context.setLineJoin(CGLineJoin.round)
            let outline = CGMutablePath()
            outline.move(to: point(15, 20))
            line(outline, 5, 20)
            quad(outline, 3, 20, 3, 18)
            line(outline, 3, 5)
            quad(outline, 3, 3, 5, 3)
            line(outline, 17, 3)
            quad(outline, 19, 3, 19, 5)
            line(outline, 19, 9)
            for (x1, y1, x2, y2) in [(7.0, 1.8, 7.0, 4.8), (15.0, 1.8, 15.0, 4.8),
                                       (6.5, 8.5, 14.5, 8.5), (6.5, 12.0, 11.5, 12.0)] {
                outline.move(to: point(CGFloat(x1), CGFloat(y1)))
                line(outline, CGFloat(x2), CGFloat(y2))
            }
            context.addPath(outline)
            context.strokePath()
            let bolt = CGMutablePath()
            bolt.move(to: point(18.5, 9.2))
            line(bolt, 12, 16)
            line(bolt, 16.2, 16)
            line(bolt, 15.1, 22.2)
            line(bolt, 22.1, 14.2)
            line(bolt, 17.7, 14.2)
            bolt.closeSubpath()
            context.addPath(bolt)
            context.fillPath()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "FlashPad"
        return image
    }

    static func appIconPNG() -> Data? {
        let size = 1024
        guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
                                            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                            isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let graphics = NSGraphicsContext(bitmapImageRep: bitmap) else { return nil }
        let context = graphics.cgContext
        context.clear(CGRect(x: 0, y: 0, width: 1024, height: 1024))
        context.saveGState()
        context.translateBy(x: 0, y: 1024)
        context.scaleBy(x: 1, y: -1)

        let tile = CGPath(roundedRect: CGRect(x: 64, y: 64, width: 896, height: 896),
                          cornerWidth: 204, cornerHeight: 204, transform: nil)
        gradient(context, tile, 0x17142B, 0x090817, 1)
        context.translateBy(x: 12, y: -8)

        let backing = CGMutablePath()
        backing.move(to: point(300, 282))
        line(backing, 664, 282)
        quad(backing, 732, 282, 719, 352)
        line(backing, 656, 699)
        quad(backing, 645, 767, 576, 767)
        line(backing, 265, 767)
        quad(backing, 194, 767, 205, 695)
        line(backing, 258, 348)
        quad(backing, 267, 282, 300, 282)
        backing.closeSubpath()
        gradient(context, backing, 0xAE7BFF, 0x6532E5, 0.2)

        let paper = CGMutablePath()
        paper.move(to: point(343, 244))
        line(paper, 697, 244)
        quad(paper, 767, 244, 754, 315)
        line(paper, 692, 662)
        quad(paper, 681, 730, 612, 730)
        line(paper, 303, 730)
        quad(paper, 232, 730, 243, 658)
        line(paper, 296, 310)
        quad(paper, 306, 244, 343, 244)
        paper.closeSubpath()
        gradient(context, paper, 0xFFFFFF, 0xE5DFFF, 0.2)

        for x in [CGFloat(389), CGFloat(494), CGFloat(599)] {
            let ring = CGMutablePath()
            ring.move(to: point(x, 215))
            line(ring, x - 8, 278)
            let shape = ring.copy(strokingWithWidth: 45, lineCap: .round, lineJoin: .round, miterLimit: 10)
            gradient(context, shape, 0xAE7BFF, 0x6532E5, 0.2)
        }

        context.setStrokeColor(color(0x9677E8))
        context.setLineWidth(28)
        context.setLineCap(CGLineCap.round)
        for (x1, y, x2) in [(345.0, 391.0, 662.0), (333.0, 474.0, 594.0), (320.0, 557.0, 500.0)] {
            context.move(to: point(CGFloat(x1), CGFloat(y)))
            context.addLine(to: point(CGFloat(x2), CGFloat(y)))
            context.strokePath()
        }

        let bolt = CGMutablePath()
        bolt.move(to: point(728, 439))
        quad(bolt, 742, 425, 752, 432)
        quad(bolt, 762, 438, 757, 453)
        line(bolt, 726, 554)
        line(bolt, 814, 554)
        quad(bolt, 832, 554, 836, 566)
        quad(bolt, 840, 576, 830, 588)
        line(bolt, 660, 794)
        quad(bolt, 648, 809, 635, 802)
        quad(bolt, 624, 796, 629, 780)
        line(bolt, 670, 664)
        line(bolt, 585, 664)
        quad(bolt, 567, 664, 563, 652)
        quad(bolt, 560, 641, 571, 629)
        bolt.closeSubpath()
        gradient(context, bolt, 0xD66CFF, 0x7837F4, 0.3)
        context.addPath(bolt)
        context.setStrokeColor(color(0x100D20))
        context.setLineWidth(16)
        context.setLineJoin(CGLineJoin.round)
        context.strokePath()
        context.restoreGState()
        return bitmap.representation(using: NSBitmapImageRep.FileType.png, properties: [:])
    }
}
