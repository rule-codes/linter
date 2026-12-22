#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Linter
    import Testing

    extension Allocations {
        @Test
        func `an accepted profile target allocates nothing`() {
            Self.record("Lint.Profile.Target.init(_:sourceRoot:)", expected: 0) {
                do throws(Lint.Profile.Error) {
                    Benchmark.consume(
                        try Lint.Profile.Target("Ordinary Target", sourceRoot: "Sources/Ordinary Target/")
                    )
                } catch {}
            }
        }
    }
#endif
