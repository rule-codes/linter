extension Lint.Profile {
    public struct Target: Hashable, Sendable {
        public let underlying: Swift.String
        public let sourceRoot: Lint.Filter.Prefix

        public init(
            _ underlying: Swift.String,
            sourceRoot: Swift.String
        ) throws(Lint.Profile.Error) {
            guard !underlying.isEmpty,
                underlying != ".", underlying != "..",
                !underlying.contains("/"), !underlying.contains("\\")
            else { throw .malformed("invalid applicability target \(underlying)") }
            let root = sourceRoot.utf8
            let name = underlying.utf8
            guard root.count == name.count + "Sources//".utf8.count,
                root.starts(with: "Sources/".utf8),
                root.dropFirst("Sources/".utf8.count).dropLast().elementsEqual(name),
                root.last == UInt8(ascii: "/")
            else {
                throw .malformed(
                    "applicability target \(underlying) must resolve to Sources/\(underlying)/"
                )
            }
            self.underlying = underlying
            self.sourceRoot = .init(sourceRoot)
        }
    }
}

extension Lint.Profile.Target {
    var sourcePrefix: Lint.Filter.Prefix {
        sourceRoot
    }
}
