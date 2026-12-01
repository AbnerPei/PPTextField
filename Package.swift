// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PPTextField",
    platforms: [.iOS(.v16)],
    products: [.library(name: "PPTextField", targets: ["PPTextField"])],
    targets: [
        .target(name: "PPTextField"),
        .testTarget(name: "PPTextFieldTests", dependencies: ["PPTextField"])
    ]
)
