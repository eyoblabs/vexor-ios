// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VexorPlayer",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "VexorPlayer", targets: ["VexorPlayer"]),
    ],
    targets: [
        .target(name: "VexorPlayer"),
        .testTarget(name: "VexorPlayerTests", dependencies: ["VexorPlayer"]),
    ]
)
