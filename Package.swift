// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Calara",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(name: "Calara", targets: ["Calara"])
    ],
    targets: [
        .target(
            name: "Calara",
            path: "Sources/Calara"
        )
    ]
)
