public import Linter_Reporter_Text
extension Lint.Reporter.Format.Channel {

    public enum Error: Swift.Error, Hashable {
        case invalid(value: Swift.String)
    }
}
