public import Lint

extension Array where Element == Lint.Run.Control.Evidence {
    @inlinable
    public var failed: [Lint.Run.Control.Evidence] {
        filter { control in
            guard control.coverage == .measured else { return false }
            return control.actualFindings != control.expectation.count
        }
    }

    @inlinable
    public var unmeasured: [Lint.Run.Control.Evidence] {
        filter {
            if case .unmeasured = $0.coverage { true } else { false }
        }
    }
}
