// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "RowBuddy",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "RowBuddy",
            path: "Sources/RowBuddy"
        )
    ]
)
