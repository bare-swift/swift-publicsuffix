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
