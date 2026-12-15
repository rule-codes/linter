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
        ),
        .library(
            name: "Linter Reporter Text",
            targets: ["Linter Reporter Text"]
        ),
        .library(
            name: "Linter Reporter SARIF",
            targets: ["Linter Reporter SARIF"]
        ),
        .library(
            name: "Linter Reporter Structured",
            targets: ["Linter Reporter Structured"]
        ),
        .executable(
            name: "swift-linter",
            targets: ["Linter CLI"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/ascii",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/glob",
            branch: "main",
            traits: ["Parser"]
        ),
        .package(
            url: "https://github.com/rule-codes/lint",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/manifest", branch: "main", traits: ["Parser"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/text", branch: "main", traits: ["Byte"]),
        .package(
            url: "https://github.com/rule-codes/package",
            branch: "main"
        ),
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
        .package(
            url: "https://github.com/rule-codes/iso-9945",
            branch: "main",
            traits: ["Terminal"]
        ),
        .package(url: "https://github.com/rule-codes/microsoft-windows-32", branch: "main", traits: ["Terminal", "Directory"]),
        .package(url: "https://github.com/rule-codes/uri", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/environment", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main", traits: ["Glob"]),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main"),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main"),
        .package(url: "https://github.com/rule-codes/manifest-loader", branch: "main"),
        .package(url: "https://github.com/rule-codes/manifest-resolver", branch: "main"),
        .package(url: "https://github.com/rule-codes/manifest-executable", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/package-manager",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/process", branch: "main"),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "604.0.0"..<"605.0.0"),
        .package(url: "https://github.com/rule-codes/command", branch: "main"),
    ],
    targets: [
        .target(
            name: "Linter Reporter Text",
            dependencies: [
                .target(name: "Linter Core"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Lint", package: "lint"),
                .product(name: "Terminal", package: "terminal"),
                .product(
                    name: "ISO 9945 Kernel Terminal",
                    package: "iso-9945",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(
                    name: "Microsoft Windows 32 Kernel Terminal",
                    package: "microsoft-windows-32",
                    condition: .when(platforms: [.windows])
                ),
            ]
        ),
        .target(
            name: "Linter Reporter SARIF",
            dependencies: [
                .target(name: "Linter Core"),
                .target(name: "Linter Reporter Text"),
                .product(name: "Lint", package: "lint"),
                .product(name: "Terminal", package: "terminal"),
                .product(name: "JSON", package: "json"),
                .product(
                    name: "ISO 9945 Kernel Terminal",
                    package: "iso-9945",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(
                    name: "Microsoft Windows 32 Kernel Terminal",
                    package: "microsoft-windows-32",
                    condition: .when(platforms: [.windows])
                ),
            ]
        ),
        .target(
            name: "Linter Reporter Structured",
            dependencies: [
                .target(name: "Linter Core"),
                .product(name: "JSON", package: "json"),
                .product(name: "Path", package: "path"),
            ]
        ),
        .target(
            name: "Linter Core",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Text", package: "text"),
                .product(name: "Glob", package: "glob"),
                .product(name: "Lint", package: "lint"),
                .product(name: "Manifest", package: "manifest"),
                .product(name: "Package", package: "package"),
                .product(name: "Environment", package: "environment"),
                .product(name: "File System", package: "file-system"),
                .product(name: "JSON", package: "json"),
                .product(name: "Manifest Executable", package: "manifest-executable"),
                .product(name: "Manifest Loader", package: "manifest-loader"),
                .product(name: "Manifest Resolver", package: "manifest-resolver"),
                .product(name: "Package Manager", package: "package-manager"),
                .product(name: "Process", package: "process"),
                .product(name: "Package Manager Model", package: "package-manager"),
                .product(name: "URI", package: "uri"),
                .product(name: "Version", package: "version"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftOperators", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "Linter",
            dependencies: [
                .target(name: "Linter Core"),
                .target(name: "Linter Reporter Text"),
                .target(name: "Linter Reporter SARIF"),
                .target(name: "Linter Reporter Structured"),
                .product(name: "Environment", package: "environment"),
                .product(name: "File System", package: "file-system"),
                .product(name: "JSON", package: "json"),
                .product(name: "Package", package: "package"),
                .product(name: "Process", package: "process"),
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
            name: "Linter CLI",
            dependencies: [
                .target(name: "Linter"),
                .product(name: "Command", package: "command"),
                .product(name: "Environment", package: "environment"),
                .product(name: "Kernel", package: "kernel"),
                .product(
                    name: "Microsoft Windows 32 Kernel Directory",
                    package: "microsoft-windows-32",
                    condition: .when(platforms: [.windows])
                ),
                .product(
                    name: "Microsoft Windows 32 Kernel Terminal",
                    package: "microsoft-windows-32",
                    condition: .when(platforms: [.windows])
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
        .executableTarget(
            name: "swift-linter-exit-fixture",
            dependencies: [
                .product(name: "Process", package: "process")
            ],
            path: "Tests/Fixtures/exit-status-executable"
        ),
        .testTarget(
            name: "Linter Core Tests",
            dependencies: [
                .target(name: "Linter"),
                .target(name: "Linter Core"),
                .target(name: "Linter Reporter Text"),
                .target(name: "Linter Reporter SARIF"),
                .product(name: "Environment", package: "environment"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Lint", package: "lint"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Text", package: "text"),
                .product(name: "File System", package: "file-system"),
                .product(name: "JSON", package: "json"),
                .product(name: "Process", package: "process"),
                .product(name: "Manifest Executable", package: "manifest-executable"),
                .product(name: "Package Manager Model", package: "package-manager"),
                .product(name: "URI", package: "uri"),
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
