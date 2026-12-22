public import Cardinal
public import Lint
public import Terminal

#if !os(Windows)
    import ISO_9945_Kernel_Terminal
#else
    import Microsoft_Windows_32_Kernel_Terminal
#endif

extension Lint.Reporter {

    public enum Text {}
}

extension Lint.Reporter.Text {

    #if !os(Windows)
        fileprivate typealias Unit = Byte
    #else
        fileprivate typealias Unit = Swift.UInt8
    #endif

    fileprivate typealias Buffer = ContiguousArray<Unit>

    fileprivate static func append(_ text: Swift.String, to buffer: inout Buffer) {
        buffer.append(contentsOf: text.utf8.lazy.map { Unit($0) })
    }

    fileprivate static func bytes(of text: Swift.String) -> Buffer {
        Buffer(text.utf8.lazy.map { Unit($0) })
    }
}

extension Lint.Reporter.Text {

    public static func emit(
        findings: [Lint.Finding],
        to write: Terminal.Stream.Write
    ) {
        for finding in findings {
            Self.write(bytes(of: line(for: finding) + "\n"), to: write)
        }
    }

    public static func emit(
        summaryFor package: Swift.String,
        activeRules: Cardinal,
        excludedRules: Cardinal,
        filesLinted: Cardinal,
        violations: Cardinal,
        findings: Cardinal,
        to write: Terminal.Stream.Write
    ) {
        var buffer = Buffer()
        buffer.reserveCapacity(package.utf8.count + Summary.capacity)
        Summary.pieces(
            package: package,
            activeRules: activeRules,
            excludedRules: excludedRules,
            filesLinted: filesLinted,
            violations: violations,
            findings: findings
        ) { append($0, to: &buffer) }
        append("\n", to: &buffer)
        Self.write(buffer, to: write)
    }

    public static func emit(
        text: Swift.String,
        to write: Terminal.Stream.Write
    ) {
        Self.write(bytes(of: text), to: write)
    }

    public static func emit(
        error message: Swift.String,
        to write: Terminal.Stream.Write
    ) {
        let prefix = "[Lint] error: "
        var buffer = Buffer()
        buffer.reserveCapacity(prefix.utf8.count + message.utf8.count + 1)
        append(prefix, to: &buffer)
        append(message, to: &buffer)
        append("\n", to: &buffer)
        Self.write(buffer, to: write)
    }

    public static func report(for findings: [Lint.Finding]) -> Swift.String {
        findings
            .map(line(for:))
            .joined(separator: "\n")
    }

    public static func line(for finding: Lint.Finding) -> Swift.String {
        let record = finding.record
        let location = record.location
        let pathOrID = location.file.path ?? location.file.id
        let prefix = "\(pathOrID):\(location.line):\(location.column): "
        let severity = "\(record.severity.wire.token): "
        let body = "\(record.identifier): \(record.message)"
        let line = prefix + severity + body
        guard let visibility = finding.visibility else { return line }

        return line + " [visibility: \(visibility.token)]"
    }
}

extension Lint.Reporter.Text {
    #if !os(Windows)
        fileprivate static func write(
            _ bytes: Buffer,
            to write: Terminal.Stream.Write
        ) {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) { _ = try write(bytes) } catch {}
        }
    #else
        fileprivate static func write(
            _ bytes: Buffer,
            to write: Terminal.Stream.Write
        ) {
            do throws(Microsoft.Windows32.Kernel.IO.Write.Error) { _ = try write(bytes) } catch {}
        }
    #endif
}
