import AppKit

@main
struct GenerateIcon {
    @MainActor
    static func main() throws {
        guard CommandLine.arguments.count == 2, let png = QuickPadIcon.appIconPNG() else {
            throw CocoaError(.fileWriteUnknown)
        }
        try png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]), options: .atomic)
    }
}
