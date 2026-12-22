import Git
import Linter
import Package_Manager_Model
import Path
import Testing
import URI
import Version

@Suite struct `Package.Dependency Tests` {

    @Test
    func `A path dependency is named after its last directory`() throws {
        let dependency = Package.Dependency.package(
            path: "../rules/naming",
            products: ["Rules"]
        )
        #expect(dependency.name == Package.Name(_unchecked: "naming"))
    }

    @Test
    func `A URL dependency is named after its repository, without the git suffix`() throws {
        let url = try URI("https://github.com/rule-codes/naming.git")
        let version = Version.Semantic(major: 1, minor: 2, patch: 3)
        let next = Version.Semantic(major: 2, minor: 0, patch: 0)
        let dependencies: [Package.Dependency] = [
            .package(url: url, version..<next, products: ["Rules"]),
            .package(url: url, from: version, products: ["Rules"]),
            .package(url: url, branch: "main", products: ["Rules"]),
        ]
        for dependency in dependencies {
            #expect(dependency.name == Package.Name(_unchecked: "naming"))
        }
        #expect(dependencies[2].source == .url(url, .branch("main")))
        #expect(dependencies[1].source == .url(url, .from(version)))
    }
}
