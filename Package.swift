// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SwiftSecureVault",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "SwiftSecureVault",
            targets: ["SwiftSecureVault"]
        ),
    ],
    targets: [
        .target(
            name: "SwiftSecureVault"
        ),
        .testTarget(
            name: "SwiftSecureVaultTests",
            dependencies: ["SwiftSecureVault"]
        ),
    ]
)
