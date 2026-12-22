public import Cardinal
public import Lint

extension Lint.Reporter.Text {

    public enum Summary {}
}

extension Lint.Reporter.Text.Summary {

    public static func line(
        package: Swift.String,
        activeRules: Cardinal,
        excludedRules: Cardinal,
        filesLinted: Cardinal,
        violations: Cardinal,
        findings: Cardinal
    ) -> Swift.String {
        var line = ""
        line.reserveCapacity(package.utf8.count + Self.capacity)
        Self.pieces(
            package: package,
            activeRules: activeRules,
            excludedRules: excludedRules,
            filesLinted: filesLinted,
            violations: violations,
            findings: findings
        ) { line += $0 }
        return line
    }

    static var capacity: Swift.Int { 192 }

    static func pieces(
        package: Swift.String,
        activeRules: Cardinal,
        excludedRules: Cardinal,
        filesLinted: Cardinal,
        violations: Cardinal,
        findings: Cardinal,
        to append: (Swift.String) -> Void
    ) {
        append(package)
        append(" · ")
        append("\(activeRules)")
        append(" active rules")
        if excludedRules > 0 {
            append(" (−")
            append("\(excludedRules)")
            append(" excluded)")
        }
        append(" · ")
        append("\(filesLinted)")
        append(filesLinted == 1 ? " file" : " files")
        append(" linted · ")
        append("\(violations)")
        append(violations == 1 ? " violation" : " violations")
        append(" · ")
        append("\(findings)")
        append(findings == 1 ? " finding" : " findings")
    }
}
