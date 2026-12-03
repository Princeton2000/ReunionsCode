// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "IgniteStarter",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/jpurnell/Ignite.git", branch: "feature/structured-data"),
        // The class's design tokens: tokens.css is generated from here, and the tests read the theme.
        // 0.25.0 is the first release with `scope:` (the :root stylesheet) and the `brand` extra.
        .package(url: "https://github.com/jpurnell/DesignTokens.git", from: "0.25.0")
    ],
    targets: [
        .executableTarget(
            name: "IgniteStarter",
            dependencies: ["Ignite", .product(name: "DesignTokens", package: "DesignTokens")]),
        .testTarget(
            name: "SiteTests",
            dependencies: [.product(name: "DesignTokens", package: "DesignTokens")]),
    ]
)
