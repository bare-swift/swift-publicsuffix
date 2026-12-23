// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import PublicSuffix

@Suite("PSL parser")
struct PSLParserTests {
    @Test("parses normal rules")
    func normalRule() {
        let text = "com\nedu\nnet\n"
        let table = PSL.parse(text)
        #expect(table["com"] == .normal)
        #expect(table["edu"] == .normal)
        #expect(table["net"] == .normal)
        #expect(table["xyz"] == nil)
    }

    @Test("parses wildcard rules with leading *.")
    func wildcardRule() {
        let text = "*.nom.br\n*.ck\n"
        let table = PSL.parse(text)
        #expect(table["*.nom.br"] == .wildcard)
        #expect(table["*.ck"] == .wildcard)
    }

    @Test("parses exception rules with leading !")
    func exceptionRule() {
        let text = "!city.kobe.jp\n!www.ck\n"
        let table = PSL.parse(text)
        #expect(table["!city.kobe.jp"] == .exception)
        #expect(table["!www.ck"] == .exception)
    }

    @Test("skips comment lines and blanks")
    func skipsCommentsAndBlanks() {
        let text = """
        // This is a comment
        com

        // Another comment
        net
        """
        let table = PSL.parse(text)
        #expect(table["com"] == .normal)
        #expect(table["net"] == .normal)
        #expect(table.count == 2)
    }

    @Test("ignores ICANN / PRIVATE section markers")
    func ignoresSectionMarkers() {
        let text = """
        // ===BEGIN ICANN DOMAINS===
        com
        // ===END ICANN DOMAINS===
        // ===BEGIN PRIVATE DOMAINS===
        github.io
        // ===END PRIVATE DOMAINS===
        """
        let table = PSL.parse(text)
        #expect(table["com"] == .normal)
        #expect(table["github.io"] == .normal)
        #expect(table.count == 2)
    }

    @Test("trims trailing whitespace on rule lines")
    func trimsWhitespace() {
        let text = "com  \nedu\t\n"
        let table = PSL.parse(text)
        #expect(table["com"] == .normal)
        #expect(table["edu"] == .normal)
    }
}

@Suite("PSL longestMatch algorithm")
struct PSLLongestMatchTests {
    /// Tiny test table covering the spec's behaviors.
    static let testTable: [String: Rule] = [
        "com": .normal,
        "uk": .normal,
        "co.uk": .normal,
        "jp": .normal,
        "kobe.jp": .normal,
        "*.kobe.jp": .wildcard,
        "!city.kobe.jp": .exception,
        "*.ck": .wildcard,
        "!www.ck": .exception,
    ]

    @Test("normal rule, single label")
    func normalSingleLabel() {
        let result = PSL.longestMatch(labels: ["example", "com"], table: Self.testTable)
        #expect(result == ["com"])
    }

    @Test("normal rule, two labels (co.uk)")
    func normalTwoLabels() {
        let result = PSL.longestMatch(labels: ["www", "example", "co", "uk"], table: Self.testTable)
        #expect(result == ["co", "uk"])
    }

    @Test("matching the suffix itself")
    func matchSuffixItself() {
        let result = PSL.longestMatch(labels: ["co", "uk"], table: Self.testTable)
        #expect(result == ["co", "uk"])
    }

    @Test("no rule matches → default rule * (TLD only)")
    func defaultRule() {
        let result = PSL.longestMatch(labels: ["foo", "xyz"], table: Self.testTable)
        #expect(result == ["xyz"])
    }

    @Test("single label, no match → default rule (TLD only)")
    func singleLabelNoMatch() {
        let result = PSL.longestMatch(labels: ["localhost"], table: Self.testTable)
        #expect(result == ["localhost"])
    }

    @Test("wildcard rule (*.kobe.jp) matches foo.kobe.jp")
    func wildcardMatch() {
        let result = PSL.longestMatch(labels: ["something", "foo", "kobe", "jp"], table: Self.testTable)
        #expect(result == ["foo", "kobe", "jp"])
    }

    @Test("exception (!city.kobe.jp) overrides wildcard")
    func exceptionMatch() {
        let result = PSL.longestMatch(labels: ["area", "city", "kobe", "jp"], table: Self.testTable)
        #expect(result == ["kobe", "jp"])
    }

    @Test("exception applied to host that IS the exception")
    func exceptionDirectMatch() {
        let result = PSL.longestMatch(labels: ["city", "kobe", "jp"], table: Self.testTable)
        #expect(result == ["kobe", "jp"])
    }

    @Test("empty labels → nil")
    func emptyInput() {
        let result = PSL.longestMatch(labels: [], table: Self.testTable)
        #expect(result == nil)
    }

    @Test("wildcard *.ck overridden by !www.ck exception")
    func wildcardDoesNotMatchExceptionTarget() {
        let result = PSL.longestMatch(labels: ["www", "ck"], table: Self.testTable)
        #expect(result == ["ck"])
    }

    @Test("wildcard *.ck matches foo.ck without exception")
    func wildcardMatchesNormal() {
        let result = PSL.longestMatch(labels: ["site", "foo", "ck"], table: Self.testTable)
        #expect(result == ["foo", "ck"])
    }
}

@Suite("PSLData smoke")
struct PSLDataSmokeTests {
    @Test("PSLData.text is non-empty")
    func textNonEmpty() {
        #expect(!PSLData.text.isEmpty)
        #expect(PSLData.text.count > 100_000)
    }

    @Test("PSLData.text parses without crashing")
    func parses() {
        let table = PSL.parse(PSLData.text)
        #expect(table.count > 5000)
        #expect(table["com"] == .normal)
        #expect(table["co.uk"] == .normal)
    }

    @Test("PSLData contains known wildcard and exception entries")
    func knownWildcardsAndExceptions() {
        let table = PSL.parse(PSLData.text)
        #expect(table["*.kobe.jp"] == .wildcard)
        #expect(table["!city.kobe.jp"] == .exception)
    }
}

@Suite("PublicSuffix public API")
struct PublicSuffixAPITests {
    @Test("publicSuffix(of:) returns suffix for known TLDs")
    func basicLookup() {
        #expect(PublicSuffix.publicSuffix(of: "example.com") == "com")
        #expect(PublicSuffix.publicSuffix(of: "www.example.co.uk") == "co.uk")
        #expect(PublicSuffix.publicSuffix(of: "subdomain.example.com") == "com")
    }

    @Test("publicSuffix(of:) returns the suffix itself when host IS the suffix")
    func suffixIsSelf() {
        #expect(PublicSuffix.publicSuffix(of: "co.uk") == "co.uk")
        #expect(PublicSuffix.publicSuffix(of: "com") == "com")
    }

    @Test("publicSuffix(of:) returns TLD for unknown suffixes (default rule *)")
    func defaultRuleApplied() {
        #expect(PublicSuffix.publicSuffix(of: "localhost") == "localhost")
        #expect(PublicSuffix.publicSuffix(of: "host.xyznopesuch") == "xyznopesuch")
    }

    @Test("publicSuffix(of:) is case-insensitive on input")
    func caseInsensitive() {
        #expect(PublicSuffix.publicSuffix(of: "Example.COM") == "com")
        #expect(PublicSuffix.publicSuffix(of: "WWW.EXAMPLE.CO.UK") == "co.uk")
    }

    @Test("publicSuffix(of:) handles trailing dot (DNS root form)")
    func trailingDot() {
        #expect(PublicSuffix.publicSuffix(of: "example.com.") == "com")
    }

    @Test("publicSuffix(of:) empty input returns nil")
    func emptyInput() {
        #expect(PublicSuffix.publicSuffix(of: "") == nil)
    }

    @Test("registrableDomain(of:) returns suffix + 1 label")
    func registrableBasic() {
        #expect(PublicSuffix.registrableDomain(of: "www.example.co.uk") == "example.co.uk")
        #expect(PublicSuffix.registrableDomain(of: "example.com") == "example.com")
        #expect(PublicSuffix.registrableDomain(of: "deep.nested.example.com") == "example.com")
    }

    @Test("registrableDomain(of:) returns nil when host IS the public suffix")
    func registrableSuffixOnly() {
        #expect(PublicSuffix.registrableDomain(of: "co.uk") == nil)
        #expect(PublicSuffix.registrableDomain(of: "com") == nil)
    }

    @Test("registrableDomain(of:) is case-insensitive")
    func registrableCaseInsensitive() {
        #expect(PublicSuffix.registrableDomain(of: "Example.CO.UK") == "example.co.uk")
    }

    @Test("registrableDomain(of:) empty input returns nil")
    func registrableEmpty() {
        #expect(PublicSuffix.registrableDomain(of: "") == nil)
    }

    @Test("isPublicSuffix(_:)")
    func isPublicSuffix() {
        #expect(PublicSuffix.isPublicSuffix("co.uk") == true)
        #expect(PublicSuffix.isPublicSuffix("com") == true)
        #expect(PublicSuffix.isPublicSuffix("example.com") == false)
        #expect(PublicSuffix.isPublicSuffix("") == false)
    }

    @Test("isPublicSuffix(_:) is case-insensitive")
    func isPublicSuffixCaseInsensitive() {
        #expect(PublicSuffix.isPublicSuffix("CO.UK") == true)
        #expect(PublicSuffix.isPublicSuffix("Com") == true)
    }
}

@Suite("PublicSuffix Mozilla canonical vectors")
struct PublicSuffixMozillaVectorsTests {
    /// Subset of <https://github.com/publicsuffix/list/blob/main/tests/test_psl.txt>.
    /// Each pair is `(input, expected-registrable-domain)`. Nil = no registrable
    /// domain (host is a public suffix or has no valid match).
    static let vectors: [(input: String, expected: String?)] = [
        // Mixed case.
        ("COM", nil),
        ("example.COM", "example.com"),
        ("WwW.example.COM", "example.com"),

        // Unlisted TLD (default rule *).
        ("example", nil),
        ("example.example", "example.example"),
        ("b.example.example", "example.example"),
        ("a.b.example.example", "example.example"),

        // TLD with only 1 rule.
        ("biz", nil),
        ("domain.biz", "domain.biz"),
        ("b.domain.biz", "domain.biz"),
        ("a.b.domain.biz", "domain.biz"),

        // TLD with some 2-level rules.
        ("com", nil),
        ("example.com", "example.com"),
        ("b.example.com", "example.com"),
        ("a.b.example.com", "example.com"),
        ("uk.com", nil),
        ("example.uk.com", "example.uk.com"),
        ("b.example.uk.com", "example.uk.com"),
        ("a.b.example.uk.com", "example.uk.com"),
        ("test.ac", "test.ac"),

        // TLD with only 1 (wildcard) rule.
        ("mm", nil),
        ("c.mm", nil),
        ("b.c.mm", "b.c.mm"),
        ("a.b.c.mm", "b.c.mm"),

        // More complex TLD.
        ("jp", nil),
        ("test.jp", "test.jp"),
        ("www.test.jp", "test.jp"),
        ("ac.jp", nil),
        ("test.ac.jp", "test.ac.jp"),
        ("www.test.ac.jp", "test.ac.jp"),
        ("kyoto.jp", nil),
        ("test.kyoto.jp", "test.kyoto.jp"),
        ("ide.kyoto.jp", nil),
        ("b.ide.kyoto.jp", "b.ide.kyoto.jp"),
        ("a.b.ide.kyoto.jp", "b.ide.kyoto.jp"),
        ("c.kobe.jp", nil),
        ("b.c.kobe.jp", "b.c.kobe.jp"),
        ("a.b.c.kobe.jp", "b.c.kobe.jp"),

        // TLD with a wildcard rule and exceptions.
        ("city.kobe.jp", "city.kobe.jp"),
        ("www.city.kobe.jp", "city.kobe.jp"),

        // US K12.
        ("us", nil),
        ("test.us", "test.us"),
        ("www.test.us", "test.us"),
        ("ak.us", nil),
        ("test.ak.us", "test.ak.us"),
        ("www.test.ak.us", "test.ak.us"),
        ("k12.ak.us", nil),
        ("test.k12.ak.us", "test.k12.ak.us"),
        ("www.test.k12.ak.us", "test.k12.ak.us"),
    ]

    @Test("Mozilla canonical vector", arguments: PublicSuffixMozillaVectorsTests.vectors)
    func vector(_ vec: (input: String, expected: String?)) {
        let result = PublicSuffix.registrableDomain(of: vec.input)
        #expect(result == vec.expected, "input='\(vec.input)' expected=\(String(describing: vec.expected)) got=\(String(describing: result))")
    }
}

@Suite("Hostile input (RFC-0059)")
struct HostileInputTests {
    // Matching looked at every suffix of the host, which was quadratic in the
    // number of labels: a 1 MiB host of one-letter labels took minutes.
    @Test func manyLabelsAreLinear() {
        let host = String(repeating: "a.", count: 200_000) + "co.uk"
        let start = ContinuousClock.now
        #expect(PublicSuffix.registrableDomain(of: host) == "a.co.uk")
        #expect(PublicSuffix.publicSuffix(of: host) == "co.uk")
        #expect(ContinuousClock.now - start < .seconds(10))
    }

    // Decoding an `xn--` label is quadratic in its length; a label over 63
    // bytes can't match a rule, so it isn't decoded.
    @Test func longPunycodeLabelIsNotDecoded() {
        let host = "a.xn--" + String(repeating: "a", count: 500_000)
        let start = ContinuousClock.now
        #expect(PublicSuffix.publicSuffix(of: host) != nil)
        #expect(ContinuousClock.now - start < .seconds(10))
    }
}
