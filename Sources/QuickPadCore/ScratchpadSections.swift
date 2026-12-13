import Foundation

/// The original UTF-8 scratchpad remains the source of truth. Only a "# "
/// prefix at the beginning of a line is structural; all other text is literal.
enum ScratchpadSections {
    struct Line {
        let range: NSRange
        let contentRange: NSRange
        let isHeading: Bool
    }

    struct Section {
        let heading: Line
        let range: NSRange
    }

    static func lines(in text: String) -> [Line] {
        let source = text as NSString
        var result: [Line] = []
        var offset = 0
        while offset < source.length {
            var start = 0, end = 0, contentsEnd = 0
            source.getLineStart(&start, end: &end, contentsEnd: &contentsEnd,
                                for: NSRange(location: offset, length: 0))
            let contentRange = NSRange(location: start, length: contentsEnd - start)
            let isHeading = contentRange.length >= 2 &&
                source.substring(with: NSRange(location: start, length: 2)) == "# "
            result.append(Line(range: NSRange(location: start, length: end - start),
                               contentRange: contentRange, isHeading: isHeading))
            offset = end
        }
        return result
    }

    static func sections(in text: String) -> [Section] {
        let headings = lines(in: text).filter { $0.isHeading }
        let length = (text as NSString).length
        return headings.enumerated().map { index, heading in
            let end = index + 1 < headings.count ? headings[index + 1].range.location : length
            return Section(heading: heading, range: NSRange(location: heading.range.location,
                                                             length: end - heading.range.location))
        }
    }

    static func plainText(_ text: String) -> String {
        let result = NSMutableString(string: text)
        for line in lines(in: text).reversed() where line.isHeading {
            result.deleteCharacters(in: NSRange(location: line.range.location, length: 2))
        }
        return result as String
    }

    static func copyText(for section: Section, in text: String) -> String {
        let value = (text as NSString).substring(with: section.range)
        // A separator is a visual decoration, never clipboard content.
        return plainText(value)
    }
}
