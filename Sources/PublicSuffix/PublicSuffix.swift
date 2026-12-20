// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Sendable, Foundation-free Mozilla Public Suffix List (PSL) longest-match
/// lookup.
///
/// Given a hostname, answer:
/// - **What is its public suffix?** (e.g. `www.example.co.uk` → `co.uk`)
/// - **What is its registrable domain?** (e.g. `www.example.co.uk` → `example.co.uk`)
///
/// ```swift
/// import PublicSuffix
///
/// PublicSuffix.publicSuffix(of: "www.example.co.uk")      // "co.uk"
/// PublicSuffix.registrableDomain(of: "www.example.co.uk") // "example.co.uk"
/// PublicSuffix.isPublicSuffix("co.uk")                    // true
/// ```
///
/// Per [RFC-0018](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0018-phase-13-anchor-internationalization.md),
/// this is Tranche 13A of Phase 13's internationalization wave.
///
/// Hosts may use ACE (`xn--`) labels or Unicode labels; results keep the form
/// that was passed in. Labels are lowercased but not otherwise normalized, so
/// for arbitrary Unicode input run `swift-idna`'s `toASCII` first.
public enum PublicSuffix: Sendable {
    /// Parsed PSL table — lazy one-time-init on first access.
    private static let table: [String: Rule] = PSL.parse(PSLData.text)

    /// Longest public suffix in `host` per the Mozilla PSL algorithm.
    ///
    /// Empty input or whitespace-only returns `nil`. Input is lowercased
    /// for comparison; a trailing dot (DNS root form) is stripped before
    /// processing.
    public static func publicSuffix(of host: String) -> String? {
        let labels = normalizeAndSplit(host)
        guard !labels.isEmpty else { return nil }
        guard let count = suffixCount(labels) else { return nil }
        return labels[(labels.count - count)...].joined(separator: ".")
    }

    /// Public suffix + one more label. Returns `nil` if `host` IS a public
    /// suffix (no registrable domain beyond it) or has no labels beyond
    /// the suffix.
    public static func registrableDomain(of host: String) -> String? {
        let labels = normalizeAndSplit(host)
        guard !labels.isEmpty else { return nil }
        guard let count = suffixCount(labels) else { return nil }
        guard labels.count > count else { return nil }
        let start = labels.count - count - 1
        return labels[start..<labels.count].joined(separator: ".")
    }

    /// Is this exact host a public suffix?
    public static func isPublicSuffix(_ candidate: String) -> Bool {
        let labels = normalizeAndSplit(candidate)
        guard !labels.isEmpty else { return false }
        return suffixCount(labels) == labels.count
    }

    /// The number of trailing labels that form the public suffix, or `nil`.
    ///
    /// The list's internationalized rules are in Unicode, so `xn--` labels are
    /// decoded for matching; callers slice the labels as given.
    private static func suffixCount(_ labels: [String]) -> Int? {
        let matchLabels = labels.map { label -> String in
            guard label.hasPrefix("xn--") else { return label }
            return Punycode.decode(label.dropFirst(4)) ?? label
        }
        return PSL.longestMatch(labels: matchLabels, table: Self.table)?.count
    }

    /// Lowercase + strip trailing dot + split into labels. A leading dot is
    /// not a valid hostname, so it yields no labels.
    private static func normalizeAndSplit(_ host: String) -> [String] {
        if host.isEmpty || host.hasPrefix(".") { return [] }
        var s = host.lowercased()
        if s.hasSuffix(".") { s.removeLast() }
        if s.isEmpty { return [] }
        return s.split(separator: ".").map(String.init)
    }
}
