import File_System
import Lint_Place
import Testing

@testable import Lint

@Suite struct `Lint.Reporter.Format.Nested Tests` {

    private static func root(testFile: Swift.String = #filePath) -> Swift.String {
        var components = testFile.split(omittingEmptySubsequences: false, whereSeparator: { $0 == "/" || $0 == "\\" })
            .map(Swift.String.init)
        _ = components.popLast()
        _ = components.popLast()
        _ = components.popLast()
        return components.joined(separator: "/")
    }

    @Test
    func `The SARIF nested fixture keeps its exact package manifest`() throws {
        let manifest = try Lint.File.Single.contents(
            of: File.Path("\(Self.root())/Tests/Fixtures/report-format-nested/Lint/Package.swift")
        ).replacing("\r\n", with: "\n")
        #expect(
            manifest == """
                // swift-tools-version: 6.4

                import PackageDescription

                let package = Package(
                  name: "report-format-nested-fixture",
                  platforms: [.macOS(.v27)],
                  dependencies: [
                    .package(url: "https://github.com/rule-codes/linter", branch: "main")
                  ],
                  targets: [
                    .executableTarget(
                      name: "Lint Runner",
                      dependencies: [
                        .product(name: "Linter", package: "linter")
                      ]
                    )
                  ],
                  swiftLanguageModes: [.v6]
                )

                """
        )
    }
}
