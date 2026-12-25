// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "linter",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Linter",
            targets: ["Linter"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/lint",
            branch: "main",
            traits: ["Reporter"]
        ),
        .package(url: "https://github.com/rule-codes/git", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/terminal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/version",
            branch: "main",
            traits: ["Parser"]
        ),
        .package(url: "https://github.com/rule-codes/uri", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/environment", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main", traits: ["Glob"]),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/package-manager",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/process", branch: "main"),
    ],
    targets: [
        .target(
            name: "Linter",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Git", package: "git"),
                .product(name: "Lint", package: "lint"),
                .product(name: "Lint Place", package: "lint"),
                .product(name: "Lint Reporter", package: "lint"),
                .product(name: "File System", package: "file-system"),
                .product(name: "JSON", package: "json"),
                .product(name: "Path", package: "path"),
                .product(name: "Package Manager Model", package: "package-manager"),
                .product(name: "URI", package: "uri"),
                .product(name: "Process", package: "process"),
                .product(name: "Process Current", package: "process"),
                .product(
                    name: "Standard Library Extensions",
                    package: "standard-library-extensions"
                ),
                .product(name: "Terminal", package: "terminal"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(
                    name: "Version",
                    package: "version"
                ),
            ]
        ),
        .executableTarget(
            name: "swift-linter-report-fixture",
            dependencies: [
                .target(name: "Linter")
            ],
            path: "Tests/Fixtures/report-format-executable"
        ),
        .executableTarget(
            name: "swift-linter-invalid-control-fixture",
            dependencies: [
                .target(name: "Linter")
            ],
            path: "Tests/Fixtures/report-format-invalid-executable"
        ),
        .executableTarget(
            name: "swift-linter-dependencies-fixture",
            dependencies: [
                .target(name: "Linter"),
                .product(name: "Package Manager Model", package: "package-manager"),
                .product(name: "Path", package: "path"),
            ],
            path: "Tests/Fixtures/dependencies-executable"
        ),
        .executableTarget(
            name: "swift-linter-bundle-fixture",
            dependencies: [
                .target(name: "Linter")
            ],
            path: "Tests/Fixtures/bundle-channel-executable"
        ),
        .executableTarget(
            name: "swift-linter-bundle-empty-fixture",
            dependencies: [
                .target(name: "Linter")
            ],
            path: "Tests/Fixtures/bundle-channel-empty-executable"
        ),
        .testTarget(
            name: "Linter Tests",
            dependencies: [
                .target(name: "Linter"),
                .product(name: "Lint Reporter", package: "lint"),
                .product(name: "Environment", package: "environment"),
                .product(name: "Lint", package: "lint"),
                .product(name: "Lint Place", package: "lint"),
                .product(name: "File System", package: "file-system"),
                .product(name: "Process", package: "process"),
                .product(name: "Git", package: "git"),
                .product(name: "Package Manager Model", package: "package-manager"),
                .product(name: "Path", package: "path"),
                .product(name: "URI", package: "uri"),
                .product(name: "Version", package: "version"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
