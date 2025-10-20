// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "InYourFaceApp",
    platforms: [
        .macOS(.v13)  // macOS 13.0 (Ventura) or later
    ],
    products: [
        .executable(
            name: "InYourFaceApp",
            targets: ["InYourFaceApp"]
        )
    ],
    dependencies: [
        // No external dependencies - using only Apple frameworks
        // This minimizes security risks and keeps the app lightweight
    ],
    targets: [
        .executableTarget(
            name: "InYourFaceApp",
            dependencies: [],
            path: "InYourFaceApp/Sources",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "InYourFaceAppTests",
            dependencies: ["InYourFaceApp"],
            path: "InYourFaceApp/Tests"
        )
    ]
)
