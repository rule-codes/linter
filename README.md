# linter

Use this package when you want to run syntax-tree lint rules over a Swift package, the kind of rule a regular expression over source text can't express, either from the linter command or from a Lint.swift file at the package root.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/linter", branch: "main")`
- `.product(name: "Linter", package: "linter")`
- `.product(name: "Linter Reporter Text", package: "linter")`
- `.product(name: "Linter Reporter SARIF", package: "linter")`
- `.product(name: "Linter Reporter Structured", package: "linter")`

## Products

- `Linter` (library)
- `Linter Reporter Text` (library)
- `Linter Reporter SARIF` (library)
- `Linter Reporter Structured` (library)
- `swift-linter` (executable)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Linter

- `Lint.Profile` (struct)
- `Lint.Profile.Applicability` (struct)
- `Lint.Profile.Error` (enum)
- `Lint.Profile.Target` (struct)
- `Lint.Reporter.Format.Channel` (enum)
- `Lint.Reporter.Format.Channel.Error` (enum)
- `Linter` (enum)
- `Linter.Command` (enum)
- `Linter.Command.Error` (enum)

### Linter_Reporter_SARIF

- `Lint.Reporter.SARIF` (enum)

### Linter_Reporter_Structured

- `Lint.Reporter.Structured` (enum)

### Linter_Reporter_Text

- `Lint.Reporter.Format` (enum)
- `Lint.Reporter.Text` (enum)
- `Lint.Reporter.Text.Summary` (enum)
