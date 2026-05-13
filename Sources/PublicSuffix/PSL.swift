// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// PSL rule kinds per <https://publicsuffix.org/list/>.
internal enum Rule: Sendable, Equatable {
    /// Plain suffix: `co.uk`, `com`. Matches an exact suffix.
    case normal
    /// Wildcard: `*.foo`. Matches `<any-label>.foo` (one label deep).
    case wildcard
    /// Exception: `!foo.bar`. Excludes `foo.bar` from a broader wildcard.
    case exception
}

/// PSL parser + longest-match algorithm. All functions are pure;
/// no global state.
internal enum PSL {
    /// Parse PSL text into a `suffix → rule` lookup table.
    ///
    /// - Lines starting with `//` are comments (skipped).
    /// - Blank lines (after trim) are skipped.
    /// - Lines starting with `*.` are wildcard rules; key includes the `*.`.
    /// - Lines starting with `!` are exception rules; key includes the `!`.
    /// - Otherwise the line is a normal rule.
    /// - Trailing whitespace on a line is trimmed; the line stops at the
    ///   first whitespace character (PSL entries don't contain spaces).
    static func parse(_ text: String) -> [String: Rule] {
        var table: [String: Rule] = [:]
        table.reserveCapacity(11_000)
        for rawLine in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let trimmed = trimASCIIWhitespace(rawLine)
            if trimmed.isEmpty { continue }
            if trimmed.hasPrefix("//") { continue }
            // PSL entries don't contain spaces; if a space appears, take
            // only the leading non-space portion (defensive).
            let key: String
            if let spaceIdx = trimmed.firstIndex(where: { $0 == " " || $0 == "\t" }) {
                key = String(trimmed[..<spaceIdx])
            } else {
                key = String(trimmed)
            }
            if key.isEmpty { continue }
            if key.hasPrefix("!") {
                table[key] = .exception
            } else if key.hasPrefix("*.") {
                table[key] = .wildcard
            } else {
                table[key] = .normal
            }
        }
        return table
    }

    private static func trimASCIIWhitespace(_ s: Substring) -> Substring {
        var start = s.startIndex
        var end = s.endIndex
        while start < end, isASCIIWS(s[start]) { start = s.index(after: start) }
        while end > start {
            let prev = s.index(before: end)
            if isASCIIWS(s[prev]) { end = prev } else { break }
        }
        return s[start..<end]
    }

    private static func isASCIIWS(_ c: Character) -> Bool {
        c == " " || c == "\t" || c == "\r"
    }
}
