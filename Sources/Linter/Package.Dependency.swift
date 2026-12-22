public import Git
public import IETF_RFC_3986
public import Package_Manager_Model
public import Path
public import URI
public import Version

extension Package.Dependency {

    @usableFromInline
    static func basename(of text: Swift.String) -> Swift.String {
        guard let last = text.split(separator: "/").last else { return text }
        return Swift.String(last)
    }

    @usableFromInline
    static func repository(of url: URI) -> Swift.String {
        var name = basename(of: url.value)
        if name.hasSuffix(".git") {
            name.removeLast(4)
        }
        return name
    }

    @inlinable
    public static func package(
        path: Path::Path,
        products: [Package.Product.Name]
    ) -> Package.Dependency {
        Package.Dependency(
            source: .path(path),
            name: Package.Name(_unchecked: basename(of: path.description)),
            products: products
        )
    }

    @inlinable
    public static func package(
        url: URI,
        _ range: Swift.Range<Version.Semantic>,
        products: [Package.Product.Name]
    ) -> Package.Dependency {
        let requirement: Package.Requirement = .range(Version.Range(range))
        return Package.Dependency(
            source: .url(url, requirement),
            name: Package.Name(_unchecked: repository(of: url)),
            products: products
        )
    }

    @inlinable
    public static func package(
        url: URI,
        from version: Version.Semantic,
        products: [Package.Product.Name]
    ) -> Package.Dependency {
        return Package.Dependency(
            source: .url(url, .from(version)),
            name: Package.Name(_unchecked: repository(of: url)),
            products: products
        )
    }

    @inlinable
    public static func package(
        url: URI,
        branch: Git.Branch,
        products: [Package.Product.Name]
    ) -> Package.Dependency {
        return Package.Dependency(
            source: .url(url, .branch(branch)),
            name: Package.Name(_unchecked: repository(of: url)),
            products: products
        )
    }
}
