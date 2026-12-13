// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "TenClip",
    platforms: [.macOS("26.0")],
    products: [
        .executable(name: "TenClip", targets: ["TenClip"])
    ],
    targets: [
        // Reine Logik ohne Benutzeroberfläche: Verlauf, Pins, Filter, Speicherung.
        .target(name: "TenClipCore", path: "App/Core"),
        // Die eigentliche Menüleisten-App.
        .executableTarget(name: "TenClip", dependencies: ["TenClipCore"], path: "App/TenClip"),
        .testTarget(name: "TenClipCoreTests", dependencies: ["TenClipCore"], path: "Tests/TenClipCoreTests")
    ]
)
