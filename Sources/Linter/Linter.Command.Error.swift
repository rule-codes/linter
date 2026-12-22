extension Linter.Command {
    public enum Error: Swift.Error, Swift.Equatable {
        case unknownOption(Swift.String)
        case usage(Swift.String)
    }
}

extension Linter.Command.Error: Swift.Hashable {}
