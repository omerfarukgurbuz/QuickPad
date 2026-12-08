import Foundation

public struct ScratchpadStore {
    public let url: URL

    public init(url: URL) { self.url = url }

    public static func standard() throws -> ScratchpadStore {
        let root = try FileManager.default.url(for: .applicationSupportDirectory,
                                                in: .userDomainMask,
                                                appropriateFor: nil, create: true)
        return ScratchpadStore(url: root.appendingPathComponent("QuickPad", isDirectory: true)
            .appendingPathComponent("scratchpad.txt"))
    }

    public func load() throws -> String {
        do { return try String(contentsOf: url, encoding: .utf8) }
        catch let error as CocoaError where error.code == .fileReadNoSuchFile { return "" }
    }

    public func save(_ text: String) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                withIntermediateDirectories: true)
        try Data(text.utf8).write(to: url, options: .atomic)
    }
}
