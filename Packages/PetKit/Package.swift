// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PetKit",
    platforms: [
        .iOS(.v17),
        // macOS is used only so `swift test` can build PetCore and PetShared on the CI runner.
        .macOS(.v14)
    ],
    products: [
        .library(name: "PetCore", targets: ["PetCore"]),
        .library(name: "PetShared", targets: ["PetShared"])
    ],
    targets: [
        .target(
            name: "PetCore",
            path: "Sources/PetCore",
            resources: [.process("Resources")]
        ),
        .target(
            name: "PetShared",
            dependencies: ["PetCore"],
            path: "Sources/PetShared"
        ),
        .testTarget(
            name: "PetCoreTests",
            dependencies: ["PetCore"],
            path: "Tests/PetCoreTests"
        )
    ]
)
