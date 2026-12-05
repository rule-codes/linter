internal import Environment
internal import File_System
internal import Manifest
internal import Manifest_Executable
internal import Manifest_Resolver
internal import Package
internal import Package_Manager_Model
internal import SwiftSyntax
internal import URI
internal import IETF_RFC_3986

extension Lint.File.Single {

    public enum Eval: Swift.Sendable {}
}

extension Lint.File.Single.Eval {

    private static let engineDependencyURL: URI =
        URI(unchecked: "https://github.com/rule-codes/linter")

    private static let engineDependencyBranch: Swift.String = "main"

    internal static func run(
        consumerPackageRoot: File.Path,
        consumerLintSwiftPath: File.Path,
        source: Swift.String,
        parsed: SourceFileSyntax,
        arguments: [Swift.String],
        nonce: Swift.String
    ) throws(Lint.File.Single.Error) -> Swift.Int32 {

        let extractedDependencies: [Package.Dependency] = try Lint.File.Single.Extractor
            .dependencies(
                parsed: parsed,
                sourcePath: consumerLintSwiftPath,
                consumerPackageRoot: consumerPackageRoot
            )

        let parentManifestPath: File.Path? = try Self.resolveParentChain(
            consumerSource: source,
            consumerPackageRoot: consumerPackageRoot,
            nonce: nonce
        )
        defer { Lint.File.Single.Channel.discard(parentManifestPath, nonce: nonce) }

        let dependencies: [Package.Dependency] =
            [try Self.linterDependency(path: Environment.read("SWIFT_LINTER_PATH"))]
            + extractedDependencies

        let environment: [Swift.String: Swift.String] = Self.environment(
            inheriting: Environment.Snapshot.current(),
            parent: parentManifestPath
        )

        let stateRoot: File.Path
        do throws(Lint.File.Single.State.Error) {
            stateRoot = try Lint.File.Single.State.create(consumerPackageRoot: consumerPackageRoot)
        } catch {
            throw .materializationFailed(reason: "create state directory: \(error)")
        }
        let evalRoot: File.Path = stateRoot / "eval"

        try Self.invalidate(resolutionAt: evalRoot)
        if let executable: Swift.String = Lint.Driver.Dispatch.Prebuilt.executable() {
            do throws(Lint.Driver.Dispatch.Prebuilt.Error) {
                return try Lint.Driver.Dispatch.Prebuilt.run(
                    executable: executable,
                    arguments: arguments,
                    environment: environment
                )
            } catch {
                throw .spawnFailed(consumerPackageRoot: consumerPackageRoot, description: "\(error)")
            }
        }
        let configuration: Manifest.Executable.Configuration = Self.configuration(
            consumerPackageRoot: consumerPackageRoot,
            consumerLintSwiftPath: consumerLintSwiftPath,
            evalRoot: evalRoot,
            dependencies: dependencies,
            arguments: arguments,
            environment: environment
        )

        do throws(Manifest.Executable.Error) {
            return try Manifest.Executable.dispatch(configuration: configuration)
        } catch {
            switch error {
            case .readFailed(let path, let description):
                throw .readFailed(path: path, description: description)

            case .materializationFailed(let reason):
                throw .materializationFailed(reason: reason)

            case .spawnFailed(let consumerPackageRoot, let description):
                throw .spawnFailed(
                    consumerPackageRoot: consumerPackageRoot,
                    description: description
                )
            }
        }
    }

    internal static func linterDependency(
        path rawPath: Swift.String?
    ) throws(Lint.File.Single.Error) -> Package.Dependency {
        guard let rawPath else {
            return Self.publishedEngineDependency()
        }
        do throws(Path::Path.Error) {
            _ = try Path::Path(rawPath)
        } catch {
            throw .materializationFailed(
                reason: "SWIFT_LINTER_PATH `\(rawPath)` is not a valid path: \(error)"
            )
        }
        return Package.Dependency(
            source: .path(rawPath),
            name: Package.Name(Self.pathIdentity(rawPath)),
            products: ["Linter"]
        )
    }

    internal static func pathIdentity(_ rawPath: Swift.String) -> Swift.String {
        rawPath.split(whereSeparator: { $0 == "/" || $0 == "\\" }).last.map(Swift.String.init)
            ?? "linter"
    }

    internal static func configuration(
        consumerPackageRoot: File.Path,
        consumerLintSwiftPath: File.Path,
        evalRoot: File.Path,
        dependencies: [Package.Dependency],
        arguments: [Swift.String],
        environment: [Swift.String: Swift.String]
    ) -> Manifest.Executable.Configuration {
        Manifest.Executable.Configuration(
            root: consumerPackageRoot,
            source: consumerLintSwiftPath,
            evalRoot: evalRoot,
            name: "Lint Eval",
            dependencies: dependencies,
            platforms: [".macOS(.v27)"],
            swiftLanguageModes: [".v6"],
            ecosystemSettings: [
                ".enableUpcomingFeature(\"ExistentialAny\")",
                ".enableUpcomingFeature(\"InternalImportsByDefault\")",
                ".enableUpcomingFeature(\"MemberImportVisibility\")",
                ".enableUpcomingFeature(\"NonisolatedNonsendingByDefault\")",
            ],
            arguments: arguments,
            environment: environment,
            toolsVersion: Version.Tools(major: 6, minor: 4)
        )
    }

    internal static func invalidate(
        resolutionAt evalRoot: File.Path
    ) throws(Lint.File.Single.Error) {
        let staleStatePaths: [File.Path] = [
            evalRoot / "Package.resolved",
            evalRoot / ".build" / "workspace-state.json",
        ]
        for path in staleStatePaths {
            do throws(File.System.Delete.Error) {
                try File(path).delete.existing()
            } catch {
                throw .materializationFailed(
                    reason: "invalidate stale eval resolution at \(path): \(error)"
                )
            }
        }
    }

    internal static func environment(
        inheriting snapshot: Environment.Snapshot,
        parent manifest: File.Path?
    ) -> [Swift.String: Swift.String] {
        var environment = snapshot
        if let manifest {
            environment.values[Lint.File.Single.Channel.parent.variable] = manifest.string
        }
        return environment.values
    }

    private static func publishedEngineDependency() -> Package.Dependency {
        let branch: Swift.String =
            Environment.read("SWIFT_LINTER_BRANCH") ?? Self.engineDependencyBranch
        return Package.Dependency(
            source: .url(Self.engineDependencyURL, branch: branch),
            name: "linter",
            products: ["Linter"]
        )
    }

    private static func resolveParentChain(
        consumerSource: Swift.String,
        consumerPackageRoot: File.Path,
        nonce: Swift.String
    ) throws(Lint.File.Single.Error) -> File.Path? {
        guard let linterPath: Swift.String = Environment.read("SWIFT_LINTER_PATH") else {
            return nil
        }
        let linter: File.Path
        do throws(Path::Path.Error) {
            linter = try File.Path(linterPath)
        } catch {
            return nil
        }
        let parentDependencies: [Manifest.Dependency] = [
            Manifest.Dependency(
                path: Lint.Driver.Manifest.checkout(File.Path.Component(unchecked: "json"), beside: linter),
                name: "json",
                product: "JSON",
                imports: ["JSON"]
            ),
            Manifest.Dependency(
                path: Lint.Driver.Manifest.checkout(File.Path.Component(unchecked: "file-system"), beside: linter),
                name: "file-system",
                product: "File System",
                imports: ["File_System"]
            ),
            Manifest.Dependency(
                path: linter,
                name: Self.pathIdentity(linterPath),
                product: "Linter",
                imports: ["Linter"]
            ),
        ]
        let parentChain: [Lint.Manifest]
        do throws(Manifest.Resolver<Lint.Manifest, Lint.Manifest>.Error) {
            parentChain = try Manifest.Resolver<Lint.Manifest, Lint.Manifest>.parents(
                from: consumerSource,
                filename: File.Path.Component(unchecked: "Lint.swift"),
                dependencies: parentDependencies
            )
        } catch {

            return nil
        }
        guard !parentChain.isEmpty else {
            return nil
        }
        let folded: Lint.Manifest = Self.foldParents(parentChain)
        do throws(Lint.File.Single.Channel.Error) {
            return try Lint.File.Single.Channel.parent.write(
                folded,
                consumerPackageRoot: consumerPackageRoot,
                nonce: nonce
            )
        } catch {
            throw .materializationFailed(reason: "write parent manifest: \(error)")
        }
    }

    private static func foldParents(_ chain: [Lint.Manifest]) -> Lint.Manifest {
        var enabled: Set<Lint.Rule.ID> = []
        var disabled: Set<Lint.Rule.ID> = []
        var excluded: [File.Path] = []
        for parent in chain {
            enabled.formUnion(parent.rules.enabled)
            disabled.formUnion(parent.rules.disabled)
            excluded.append(contentsOf: parent.excluded)
        }
        return Lint.Manifest(
            enabled: enabled,
            disabled: disabled,
            excluded: excluded
        )
    }
}
