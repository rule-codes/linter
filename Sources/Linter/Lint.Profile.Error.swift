extension Lint.Profile {
    public enum Error: Swift.Error {
        case path(Swift.String)
        case read(Swift.String)
        case malformed(Swift.String)
        case schema(Swift.Int)
        case bundle(Swift.String)
        case rules(Swift.String)
    }
}

extension Lint.Profile.Error: Swift.Equatable {}
extension Lint.Profile.Error: Swift.Hashable {}
