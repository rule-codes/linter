import Environment
import Lint_Reporter
import Linter
import Process
import Testing

#if canImport(Darwin)
    import Darwin
#elseif canImport(Glibc)
    import Glibc
#endif

#if canImport(Darwin) || canImport(Glibc)

    enum `Lint.Reporter.Format Process Tests` {}

    extension `Lint.Reporter.Format Process Tests` {
        @Suite(.serialized)
        struct Test {}
    }

    extension `Lint.Reporter.Format Process Tests`.Test {
        fileprivate enum Executable {}
    }

    extension `Lint.Reporter.Format Process Tests`.Test.Executable {
        fileprivate static let runner = "swift-linter-report-fixture"
        fileprivate static let invalidRunner = "swift-linter-invalid-control-fixture"

        #if canImport(Darwin)
            fileprivate static let imageMarker: @convention(c) () -> Void = {}
        #endif

        fileprivate static func string(fromNulTerminated buffer: [CChar]) -> Swift.String {
            buffer.withUnsafeBufferPointer { pointer in
                guard let baseAddress = pointer.baseAddress else { return "" }
                return unsafe Swift.String(cString: baseAddress)
            }
        }

        fileprivate static func runningImagePath() -> Swift.String? {
            #if canImport(Darwin)
                var info = unsafe Dl_info()
                let address: UnsafeRawPointer = unsafe unsafeBitCast(
                    Self.imageMarker,
                    to: UnsafeRawPointer.self
                )
                guard unsafe dladdr(address, &info) != 0 else { return nil }
                guard let name = unsafe info.dli_fname else { return nil }
                return unsafe Swift.String(cString: name)
            #elseif canImport(Glibc)
                var buffer = [CChar](repeating: 0, count: 4096)
                let written = unsafe readlink(
                    "/proc/self/exe",
                    &buffer,
                    buffer.indices.dropLast().count
                )
                guard written > 0 else { return nil }
                buffer[written] = 0
                return Self.string(fromNulTerminated: buffer)
            #else
                return nil
            #endif
        }

        fileprivate static func isExecutable(_ path: Swift.String) -> Swift.Bool {
            path.withCString { unsafe access($0, X_OK) == 0 }
        }

        fileprivate static func product(
            _ name: Swift.String,
            variable: Swift.String
        ) -> Swift.String? {
            if let value = unsafe getenv(variable) {
                let candidate = unsafe Swift.String(cString: value)
                if isExecutable(candidate) { return candidate }
            }
            return built(name)
        }

        fileprivate static func built(_ name: Swift.String) -> Swift.String? {
            guard let executable = runningImagePath(),
                let separator = executable.lastIndex(of: "/")
            else { return nil }
            var directory = Swift.String(executable[..<separator])
            for _ in 0..<5 {
                let candidate = "\(directory)/\(name)"
                if isExecutable(candidate) { return candidate }
                guard let separator = directory.lastIndex(of: "/"),
                    separator != directory.startIndex
                else { break }
                directory = Swift.String(directory[..<separator])
            }
            return nil
        }

        fileprivate static func root(
            testFile: Swift.String = #filePath
        ) -> Swift.String {
            var components =
                testFile
                .split(omittingEmptySubsequences: false, whereSeparator: { $0 == "/" || $0 == "\\" })
                .map(Swift.String.init)
            _ = components.popLast()
            _ = components.popLast()
            _ = components.popLast()
            return components.joined(separator: "/")
        }

        fileprivate static func fixture(_ name: Swift.String) -> Swift.String {
            "\(root())/Tests/Fixtures/\(name)"
        }

        fileprivate static func environment(
            format: Swift.String? = nil,
            policy: Swift.String? = nil,
            bundle: Swift.String? = nil
        ) -> [Swift.String: Swift.String] {
            var values = Environment.Snapshot.current().values
            _ = values.removeValue(forKey: Lint.Reporter.Format.Channel.variable)
            _ = values.removeValue(forKey: Lint.Run.Policy.Channel.variable)
            _ = values.removeValue(forKey: Lint.Rule.Bundle.Baked.Channel.variable)
            _ = values.removeValue(forKey: Lint.File.Single.Channel.selection.variable)
            _ = values.removeValue(forKey: Lint.File.Single.Channel.parent.variable)
            _ = values.removeValue(forKey: "SWIFT_LINTER_RUNNER")
            _ = values.removeValue(forKey: "SWIFT_LINTER_PATH")
            _ = values.removeValue(forKey: Lint.Driver.Dispatch.Prebuilt.variable)
            if let format { values[Lint.Reporter.Format.Channel.variable] = format }
            if let policy { values[Lint.Run.Policy.Channel.variable] = policy }
            if let bundle { values[Lint.Rule.Bundle.Baked.Channel.variable] = bundle }
            return values
        }

        fileprivate static func run(
            _ executable: Swift.String,
            arguments: [Swift.String],
            environment: [Swift.String: Swift.String],
            timeout: Swift.Duration = .seconds(600)
        ) -> Process.Output? {
            let configuration = Process.Spawn.Configuration(
                executable: executable,
                arguments: arguments,
                environment: environment,
                stdout: .pipe,
                stderr: .pipe,
                timeout: timeout
            )
            do throws(Process.Error) {
                return try Process.Spawn.run(configuration)
            } catch {
                Issue.record("spawn failed for \(executable): \(error)")
                return nil
            }
        }

        fileprivate static func stdout(_ output: Process.Output) -> Swift.String {
            Swift.String(decoding: output.stdout ?? [], as: UTF8.self)
        }

        fileprivate static func stderr(_ output: Process.Output) -> Swift.String {
            Swift.String(decoding: output.stderr ?? [], as: UTF8.self)
        }

        fileprivate static func requireBuilt(_ name: Swift.String) -> Swift.String? {
            guard let path = built(name) else {
                Issue.record(Comment(rawValue: missing(name)))
                return nil
            }
            return path
        }

        fileprivate static func missing(_ name: Swift.String) -> Swift.String {
            "helper executable '\(name)' not found from \(runningImagePath() ?? "<unknown image>")"
        }
    }

    extension Lint.Reporter.Format {
        @Suite struct `Process Integration` {}
    }

    extension Lint.Reporter.Format.`Process Integration` {
        @Test
        func `Unset format remains byte identical to explicit text in a configured executable`() {
            guard
                let runner = `Lint.Reporter.Format Process Tests`.Test.Executable.product(
                    `Lint.Reporter.Format Process Tests`.Test.Executable.runner,
                    variable: "SWIFT_LINTER_TEST_RUNNER"
                )
            else {
                Issue.record(
                    Comment(
                        rawValue: `Lint.Reporter.Format Process Tests`.Test.Executable.missing(
                            "swift-linter-report-fixture"
                        )
                    )
                )
                return
            }
            let arguments = [`Lint.Reporter.Format Process Tests`.Test.Executable.fixture("report-format-direct")]

            let alphaBundle = "alpha"
            guard
                let unset = `Lint.Reporter.Format Process Tests`.Test.Executable.run(
                    runner,
                    arguments: arguments,
                    environment: `Lint.Reporter.Format Process Tests`.Test.Executable.environment(
                        bundle: alphaBundle
                    )
                ),
                let text = `Lint.Reporter.Format Process Tests`.Test.Executable.run(
                    runner,
                    arguments: arguments,
                    environment: `Lint.Reporter.Format Process Tests`.Test.Executable.environment(
                        format: Lint.Reporter.Format.Channel.value(.text),
                        bundle: alphaBundle
                    )
                )
            else { return }
            #expect(unset.status == .exited(code: 0))
            #expect(text.status == .exited(code: 0))
            #expect(unset.stdout == text.stdout)
            #expect(unset.stderr == text.stderr)
            #expect(
                `Lint.Reporter.Format Process Tests`.Test.Executable.stdout(unset).contains(
                    ":1:1: error: report format fixture: fixture rule fired"
                )
            )
            #expect(
                `Lint.Reporter.Format Process Tests`.Test.Executable.stderr(unset).contains("1 violation")
            )
        }

        @Test
        func `The SARIF format writes one result for each finding to stdout`() {
            guard
                let runner = `Lint.Reporter.Format Process Tests`.Test.Executable.requireBuilt(
                    `Lint.Reporter.Format Process Tests`.Test.Executable.runner
                ),
                let output = `Lint.Reporter.Format Process Tests`.Test.Executable.run(
                    runner,
                    arguments: [`Lint.Reporter.Format Process Tests`.Test.Executable.fixture("report-format-direct")],
                    environment: `Lint.Reporter.Format Process Tests`.Test.Executable.environment(
                        format: Lint.Reporter.Format.Channel.value(.sarif),
                        bundle: "alpha"
                    )
                )
            else { return }
            #expect(output.status == .exited(code: 0))
            let stdout = `Lint.Reporter.Format Process Tests`.Test.Executable.stdout(output)
            #expect(stdout.contains("\"2.1.0\""))
            #expect(stdout.contains("report format fixture"))
        }

        @Test
        func `A runner that declares its dependencies lints with the rules it declares`() {
            guard
                let runner = `Lint.Reporter.Format Process Tests`.Test.Executable.requireBuilt(
                    "swift-linter-dependencies-fixture"
                ),
                let output = `Lint.Reporter.Format Process Tests`.Test.Executable.run(
                    runner,
                    arguments: [`Lint.Reporter.Format Process Tests`.Test.Executable.fixture("report-format-direct")],
                    environment: `Lint.Reporter.Format Process Tests`.Test.Executable.environment()
                )
            else { return }
            #expect(output.status == .exited(code: 0))
            #expect(
                `Lint.Reporter.Format Process Tests`.Test.Executable.stdout(output).contains(
                    "error: dependencies fixture: dependencies fixture fired"
                )
            )
        }

        @Test
        func `Invalid format exits nonzero with a visible stderr diagnostic and no stdout`() {
            guard
                let runner = `Lint.Reporter.Format Process Tests`.Test.Executable.product(
                    `Lint.Reporter.Format Process Tests`.Test.Executable.runner,
                    variable: "SWIFT_LINTER_TEST_RUNNER"
                )
            else {
                Issue.record(
                    Comment(
                        rawValue: `Lint.Reporter.Format Process Tests`.Test.Executable.missing(
                            "swift-linter-report-fixture"
                        )
                    )
                )
                return
            }
            guard
                let output = `Lint.Reporter.Format Process Tests`.Test.Executable.run(
                    runner,
                    arguments: [
                        `Lint.Reporter.Format Process Tests`.Test.Executable.fixture("report-format-direct")
                    ],
                    environment: `Lint.Reporter.Format Process Tests`.Test.Executable.environment(
                        format: "checkstyle",
                        bundle: "alpha"
                    )
                )
            else { return }
            #expect(output.status == .exited(code: 1))
            #expect(output.stdout?.isEmpty == true)
            #expect(
                `Lint.Reporter.Format Process Tests`.Test.Executable.stderr(output).contains(
                    "[Lint] error: output-format channel:"
                )
            )
        }

        @Test
        func `Invalid control catalog exits nonzero with a visible stderr diagnostic and no stdout`() {
            guard
                let runner = `Lint.Reporter.Format Process Tests`.Test.Executable.product(
                    `Lint.Reporter.Format Process Tests`.Test.Executable.invalidRunner,
                    variable: "SWIFT_LINTER_TEST_INVALID_RUNNER"
                )
            else {
                Issue.record(
                    Comment(
                        rawValue: `Lint.Reporter.Format Process Tests`.Test.Executable.missing(
                            `Lint.Reporter.Format Process Tests`.Test.Executable.invalidRunner
                        )
                    )
                )
                return
            }
            guard
                let output = `Lint.Reporter.Format Process Tests`.Test.Executable.run(
                    runner,
                    arguments: [
                        `Lint.Reporter.Format Process Tests`.Test.Executable.fixture("report-format-direct")
                    ],
                    environment: `Lint.Reporter.Format Process Tests`.Test.Executable.environment(
                        format: Lint.Reporter.Format.Channel.value(.structured),
                        bundle: "alpha"
                    )
                )
            else { return }
            #expect(output.status == .exited(code: 1))
            #expect(output.stdout?.isEmpty == true)
            #expect(
                `Lint.Reporter.Format Process Tests`.Test.Executable.stderr(output).contains(
                    "[Lint] error: source measurement failed: invalidControlCatalog"
                )
            )
        }

        @Test
        func `A missing package-built dispatch executable fails the test instead of skipping`() {
            withKnownIssue {
                #expect(
                    `Lint.Reporter.Format Process Tests`.Test.Executable.requireBuilt(
                        "swift-linter-absent-dispatch-fixture"
                    ) == nil
                )
            }
        }
    }

#endif
