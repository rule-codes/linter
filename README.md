# linter

Use this package when you want to run syntax-tree lint rules over a Swift package, the kind of rule a regular expression over source text can't express, from a Lint.swift file at the package root. The command swift-linter, which runs that file, is in rule-codes/linter-cli.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/linter", branch: "main")`
- `.product(name: "Linter", package: "linter")`

## Products

- `Linter` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Linter

- `Linter` (enum)
- `Linter.Command` (enum)
- `Linter.Command.Error` (enum)
