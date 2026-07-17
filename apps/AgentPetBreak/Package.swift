// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "AgentPetBreak",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "AgentPetBreakCore", targets: ["AgentPetBreakCore"]),
        .executable(name: "AgentPetBreak", targets: ["AgentPetBreak"])
    ],
    targets: [
        .target(
            name: "AgentPetBreakCore"
        ),
        .executableTarget(
            name: "AgentPetBreak",
            dependencies: ["AgentPetBreakCore"],
            resources: [
                .copy("Resources/spritesheet.webp")
            ]
        ),
        .testTarget(
            name: "AgentPetBreakCoreTests",
            dependencies: ["AgentPetBreakCore"]
        )
    ]
)
