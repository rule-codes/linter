public import File_System
public import Glob
public import Lint
internal import SwiftParser
internal import SwiftSyntax

extension Lint.Source {

    public enum Walker {}
}

extension Lint.Source.Walker {

    /// The pattern `text` spells; `text` is a constant of this file, known to parse.
    private static func pattern(_ text: Swift.String) -> Glob.Pattern {
        do throws(Glob.Error) {
            return try Glob.Pattern(text)
        } catch {
            preconditionFailure("not a glob pattern: \(text) (\(error))")
        }
    }

    public static let included: [Glob.Pattern] = [pattern("**/*.swift")]

    public static let excluded: [Glob.Pattern] = [
        pattern("**/.build/**"),
        pattern("**/.swiftpm/**"),
        pattern("**/.benchmarks/**"),
        pattern("**/DerivedData/**"),
        pattern("**/Carthage/**"),
        pattern("**/Pods/**"),
        pattern("**/*.docc/**"),
    ]

    public static func paths(under root: File.Path) -> [Lint.Source.Path] {

        if root.components.last?.extension?.string == "swift" {
            return [Lint.Source.Path("")]
        }

        let directory = File.Directory(root)
        let files: [File]
        do throws(Glob.Error) {
            files = try directory.glob.files(
                include: included,
                excluding: excluded
            )
        } catch {
            return []
        }

        let nestedPackageRoots = Self.nestedPackageRoots(among: files, under: root)

        var results: [Lint.Source.Path] = []
        results.reserveCapacity(files.count)
        for file in files {
            if nestedPackageRoots.contains(where: { file.path.hasPrefix($0) }) {
                continue
            }
            guard let relative = file.path.relative(to: root),
                !Self.isDocumentation(relative)
            else {
                continue
            }
            results.append(Lint.Source.Path(relative))
        }
        return results.sorted(by: { $0.underlying < $1.underlying })
    }

    /// Whether a file says, in the comments it begins with, that a program writes it
    /// (`// swift-format-ignore-file`): the formatter leaves it alone, and so does the lint.
    internal static func isGenerated(_ tree: SourceFileSyntax) -> Swift.Bool {
        guard let first = tree.firstToken(viewMode: .sourceAccurate) else { return false }
        return first.leadingTrivia.contains { piece in
            if case .lineComment(let text) = piece { return text == "// swift-format-ignore-file" }
            return false
        }
    }

    public static let documentation: [Glob.Pattern] = [pattern("**/*.md")]

    public static func packages(under root: File.Path) -> Swift.Set<Swift.String> {
        guard root.components.last?.extension?.string != "swift" else { return [] }
        let files: [File]
        do throws(Glob.Error) {
            files = try File.Directory(root).glob.files(include: [pattern("**/Package.swift")], excluding: excluded)
        } catch {
            return []
        }
        return Swift.Set(
            Self.nestedPackageRoots(among: files, under: root).compactMap { parent in
                parent.relative(to: root).map { $0.components.map(\.string).joined(separator: "/") }
            }
        )
    }

    fileprivate static func nestedPackageRoots(among files: [File], under root: File.Path) -> [File.Path] {
        files.compactMap { file in
            guard file.path.components.last?.string == "Package.swift",
                let relative = file.path.relative(to: root),
                !Self.isDocumentation(relative),
                let parent = file.path.parent,
                parent != root,
                let source = try? Lint.File.Single.contents(of: file.path),
                Self.isPackageManifest(source)
            else { return nil }
            return parent
        }
    }

    public static func documents(under root: File.Path) -> Swift.Set<Swift.String> {
        guard root.components.last?.extension?.string != "swift" else { return [] }
        let files: [File]
        do throws(Glob.Error) {
            files = try File.Directory(root).glob.files(
                include: documentation,
                excluding: excluded.filter { $0.raw != "**/*.docc/**" }
            )
        } catch {
            return []
        }
        return Swift.Set(
            files.compactMap { file in
                file.path.relative(to: root).map { $0.components.map(\.string).joined(separator: "/") }
            }
        )
    }

    internal static func isDocumentation(_ relative: File.Path) -> Swift.Bool {
        relative.components.dropLast().contains { $0.extension?.string == "docc" }
    }

    internal static func isPackageManifest(_ source: Swift.String) -> Swift.Bool {
        Self.isPackageManifest(in: Parser.parse(source: source).statements)
    }

    fileprivate static func isPackageManifest(
        in statements: CodeBlockItemListSyntax
    ) -> Swift.Bool {
        statements.contains { statement in
            if let conditional = statement.item.as(IfConfigDeclSyntax.self) {
                return conditional.clauses.contains { clause in
                    guard case .statements(let statements)? = clause.elements else { return false }
                    return Self.isPackageManifest(in: statements)
                }
            }
            if let declaration = statement.item.as(ImportDeclSyntax.self) {
                return declaration.path.first?.name.text == "PackageDescription"
            }
            guard let declaration = statement.item.as(VariableDeclSyntax.self) else { return false }
            return declaration.bindings.contains { binding in
                guard binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text == "package",
                    let call = binding.initializer?.value.as(FunctionCallExprSyntax.self)
                else { return false }
                return call.calledExpression.as(DeclReferenceExprSyntax.self)?.baseName.text == "Package"
            }
        }
    }
}
