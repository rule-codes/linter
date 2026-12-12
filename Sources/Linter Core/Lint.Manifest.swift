public import File_System
public import JSON
public import Lint

extension Lint {

    public struct Manifest: Sendable, Hashable {

        public let rules: Rules

        public let excluded: [File_System::File.Path]

        public init(
            enabled: Set<Lint.Rule.ID> = [],
            disabled: Set<Lint.Rule.ID> = [],
            excluded: [File_System::File.Path] = []
        ) {
            self.rules = Rules(enabled: enabled, disabled: disabled)
            self.excluded = excluded
        }
    }
}

extension Lint.Manifest: JSON.Coded {

    public static var coder: Self.Coder { Self.Coder() }
}
