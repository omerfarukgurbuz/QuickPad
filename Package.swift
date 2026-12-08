// swift-tools-version: 5.9
import PackageDescription
let package = Package(
    name: "QuickPad",
    platforms: [.macOS(.v13)],
    products: [.library(name: "QuickPadCore", targets: ["QuickPadCore"])],
    targets: [
        .target(name: "QuickPadCore"),
        .testTarget(name: "QuickPadCoreTests", dependencies: ["QuickPadCore"])
    ]
)
