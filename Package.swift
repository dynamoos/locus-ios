// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "locus",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "Domain", targets: ["Domain"]),
        .library(name: "Application", targets: ["Application"]),
        .library(name: "Infrastructure", targets: ["Infrastructure"]),
        .library(name: "Presentation", targets: ["Presentation"])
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
            dependencies: ["Application", "Domain", "IdeviceFFI"]
        ),
        .binaryTarget(
            name: "IdeviceFFI",
            path: "Vendor/IdeviceFFI.xcframework"
        ),
        .target(
            name: "Presentation",
            dependencies: ["Application", "Domain"]
        ),
        .testTarget(
            name: "DomainTests",
            dependencies: ["Domain"]
        ),
        .testTarget(
            name: "ApplicationTests",
            dependencies: ["Application", "Infrastructure", "Domain"]
        ),
        .testTarget(
            name: "InfrastructureTests",
            dependencies: ["Infrastructure", "Domain"]
        ),
        .testTarget(
            name: "PresentationTests",
            dependencies: ["Presentation", "Application", "Infrastructure", "Domain"]
        )
    ]
)
