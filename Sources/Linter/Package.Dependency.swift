public import Git
public import IETF_RFC_3986
public import Package_Manager_Model
public import Path
public import URI
public import Version

extension Package.Dependency {

    @inlinable
    public static func package(
        path: Path::Path,
        products: [Package.Product.Name]
    ) -> Package.Dependency {
        let text: Swift.String = path.description
        let basename: Swift.String = text.split(separator: "/").last.map(Swift.String.init) ?? text
        return Package.Dependency(
            source: .path(path),
            name: Package.Name(_unchecked: basename),
            products: products
        )
    }

    @inlinable
    public static func package(
        url: URI,
        _ range: Swift.Range<Version.Semantic>,
        products: [Package.Product.Name]
    ) -> Package.Dependency {
        var name: Swift.String = url.value.split(separator: "/").last.map(Swift.String.init) ?? url.value
        if name.hasSuffix(".git") {
            name.removeLast(4)
        }
        let requirement: Package.Requirement = .range(Version.Range(range))
        return Package.Dependency(
            source: .url(url, requirement),
            name: Package.Name(_unchecked: name),
            products: products
        )
    }

    @inlinable
    public static func package(
        url: URI,
        from version: Version.Semantic,
        products: [Package.Product.Name]
    ) -> Package.Dependency {
        var name: Swift.String = url.value.split(separator: "/").last.map(Swift.String.init) ?? url.value
        if name.hasSuffix(".git") {
            name.removeLast(4)
        }
        return Package.Dependency(
            source: .url(url, .from(version)),
            name: Package.Name(_unchecked: name),
            products: products
        )
    }

    @inlinable
    public static func package(
        url: URI,
        branch: Git.Branch,
        products: [Package.Product.Name]
    ) -> Package.Dependency {
        var name: Swift.String = url.value.split(separator: "/").last.map(Swift.String.init) ?? url.value
        if name.hasSuffix(".git") {
            name.removeLast(4)
        }
        return Package.Dependency(
            source: .url(url, .branch(branch.rawValue)),
            name: Package.Name(_unchecked: name),
            products: products
        )
    }
}
