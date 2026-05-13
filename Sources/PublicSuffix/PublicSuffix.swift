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
/// **Input is ASCII-only.** For Unicode hostnames, run `swift-idna`'s
/// `toASCII` first (Tranche 13B).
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
        return PSL.longestMatch(labels: labels, table: Self.table)?
            .joined(separator: ".")
    }

    /// Public suffix + one more label. Returns `nil` if `host` IS a public
    /// suffix (no registrable domain beyond it) or has no labels beyond
    /// the suffix.
    public static func registrableDomain(of host: String) -> String? {
        let labels = normalizeAndSplit(host)
        guard !labels.isEmpty else { return nil }
        guard let suffixLabels = PSL.longestMatch(labels: labels, table: Self.table) else {
            return nil
        }
        guard labels.count > suffixLabels.count else { return nil }
        let start = labels.count - suffixLabels.count - 1
        return labels[start..<labels.count].joined(separator: ".")
    }

    /// Is this exact host a public suffix?
    public static func isPublicSuffix(_ candidate: String) -> Bool {
        let labels = normalizeAndSplit(candidate)
        guard !labels.isEmpty else { return false }
        guard let suffixLabels = PSL.longestMatch(labels: labels, table: Self.table) else {
            return false
        }
        return suffixLabels == labels
    }

    /// Lowercase + strip trailing dot + split into labels.
    private static func normalizeAndSplit(_ host: String) -> [String] {
        if host.isEmpty { return [] }
        var s = host.lowercased()
        if s.hasSuffix(".") { s.removeLast() }
        if s.isEmpty { return [] }
        return s.split(separator: ".").map(String.init)
    }
}
