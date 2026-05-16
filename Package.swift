// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "mmiro",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "mmiro",
            path: "Sources/mmiro",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
