// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Testing
import PublicSuffix

@Suite("test_psl.txt")
struct PSLTestVectorTests {
    @Test("checkPublicSuffix", arguments: PSLTestVectors.checks.map(\.line))
    func check(line: Int) {
        let entry = PSLTestVectors.checks.first { $0.line == line }!
        let got = entry.input.flatMap { PublicSuffix.registrableDomain(of: $0) }
        #expect(got == entry.registrable, "line \(line): \(entry.input ?? "nil")")
    }
}
