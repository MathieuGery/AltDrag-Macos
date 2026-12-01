// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "AltDrag",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "AltDrag", path: "Sources/AltDrag")
    ]
)
