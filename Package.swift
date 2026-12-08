// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "locus",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(name: "Domain", targets: ["Domain"]),
        .library(name: "Application", targets: ["Application"]),
        .library(name: "Infrastructure", targets: ["Infrastructure"])
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Domain"
        ),
        .target(
            name: "Application",
            dependencies: ["Domain"]
        ),
        .target(
            name: "Infrastructure",
            dependencies: ["Application", "Domain"]
        ),
        .testTarget(
            name: "ApplicationTests",
            dependencies: ["Application", "Infrastructure", "Domain"]
        )
    ]
)
