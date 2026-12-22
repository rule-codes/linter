import Linter
import Package_Manager_Model
import Path

extension Lint.Rule {
    fileprivate static let `dependencies fixture` = Lint.Rule(
        id: "dependencies fixture",
        default: .error,
        controls: [
            .init(
                id: "dependencies fixture positive",
                source: "let value = 0",
                path: "Controls/Dependencies.swift",
                expectation: .findings(1)
            )
        ],
        observe: Lint.Rule.measured { source, severity in
            [
                Diagnostic.Record(
                    location: Source.Location(
                        fileID: source.file.name.id,
                        filePath: source.file.name.path,
                        line: 1,
                        column: 1
                    ),
                    severity: severity,
                    identifier: "dependencies fixture",
                    message: "dependencies fixture fired"
                )
            ]
        }
    )
}

Lint.run(dependencies: [.package(path: "../rules", products: ["Rules"])]) {
    Lint.Rule.Configuration.enable(.`dependencies fixture`)
}
