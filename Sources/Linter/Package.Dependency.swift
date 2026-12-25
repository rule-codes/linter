public import Git
public import IETF_RFC_3986
public import Package_Manager_Model
public import Path
public import URI
public import Version

extension Package.Dependency {

    @usableFromInline
    static func basename(of text: Swift.String) -> Swift.Substring {
        guard let end = text.lastIndex(where: { $0 != "/" }) else { return text[...] }
        let head = text[...end]
        guard let slash = head.lastIndex(of: "/") else { return head }
        return head[head.index(after: slash)...]
    }

    @usableFromInline
    static func repository(of url: URI) -> Swift.String {
        var name = basename(of: url.value)
        if name.hasSuffix(".git") {
            name = name.dropLast(4)
        }
        return Swift.String(name)
    }

    @inlinable
    public static func package(
        path: Path::Path,
        products: [Package.Product.Name]
    ) -> Package.Dependency {
        let last = Path::Path.Components(path).last ?? path
        return Package.Dependency(
            source: .path(path),
            name: Package.Name(_unchecked: last.description),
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
