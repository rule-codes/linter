import Testing

@testable import Linter

enum `Linter.Command Tests` {}

extension `Linter.Command Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `Linter.Command Tests`.Test.Unit {
    @Test
    func `inventory alone is the inventory command`() throws {
        #expect(try Linter.Command.parse(["--inventory"]) == .inventory)
    }

    @Test
    func `profile with a profile and a path is the profile command`() throws {
        #expect(
            try Linter.Command.parse(["--profile", "gamma.json", "/tmp/empty"])
                == .profile(path: "gamma.json", paths: ["/tmp/empty"])
        )
    }

    @Test
    func `plain paths are linted`() throws {
        #expect(
            try Linter.Command.parse(["Sources", "Tests/Fixtures"])
                == .lint(paths: ["Sources", "Tests/Fixtures"])
        )
    }

    @Test
    func `profile-check is rejected as an unknown option before any linting`() {
        #expect(throws: Linter.Command.Error.unknownOption("--profile-check")) {
            try Linter.Command.parse(["--profile-check", "gamma.json"])
        }
    }

    @Test
    func `an unknown option is rejected`() {
        #expect(throws: Linter.Command.Error.unknownOption("--bogus")) {
            try Linter.Command.parse(["--bogus"])
        }
    }
}

extension `Linter.Command Tests`.Test.`Edge Case` {
    @Test
    func `no arguments lint the current directory`() throws {
        #expect(try Linter.Command.parse([]) == .lint(paths: []))
    }

    @Test
    func `profile without a path is a usage error`() {
        #expect(
            throws: Linter.Command.Error.usage(
                "profile invocation requires --profile <profile.json> <path> ..."
            )
        ) {
            try Linter.Command.parse(["--profile", "gamma.json"])
        }
    }

    @Test
    func `inventory with further arguments is a usage error`() {
        #expect(throws: Linter.Command.Error.usage("--inventory takes no further arguments")) {
            try Linter.Command.parse(["--inventory", "Sources"])
        }
    }

    @Test
    func `a path after a leading path is never read as an option`() throws {
        #expect(
            try Linter.Command.parse(["Sources", "--bogus"]) == .lint(paths: ["Sources", "--bogus"])
        )
    }
}
