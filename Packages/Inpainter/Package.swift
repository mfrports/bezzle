// swift-tools-version: 5.9
import PackageDescription

// Fills in what stood behind something taken out of a picture: the background of Bezzle's Split
// Subject and Background. Plain Swift with Foundation alone, so the Mac app, Bezzle for Windows and
// a command line can all build it. Always built optimized, also inside a Debug build of the app:
// unoptimized it would take minutes for what takes a second. See README.md.
let package = Package(
    name: "Inpainter",
    platforms: [.macOS(.v14)],
    products: [.library(name: "Inpainter", targets: ["Inpainter"])],
    targets: [
        .target(
            name: "Inpainter",
            path: "Sources/Inpainter",
            swiftSettings: [.unsafeFlags(["-O"])]
        ),
        // Fills a hole in a picture file and measures fills against the truth: for working on the engine.
        .executableTarget(
            name: "inpaint-cli",
            dependencies: ["Inpainter"],
            path: "Sources/inpaint-cli"
        ),
        .testTarget(
            name: "InpainterTests",
            dependencies: ["Inpainter"],
            path: "Tests/InpainterTests"
        ),
    ],
    swiftLanguageVersions: [.v5]
)
