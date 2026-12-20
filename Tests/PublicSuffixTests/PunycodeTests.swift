// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Testing
@testable import PublicSuffix

@Suite("Punycode decoding")
struct PunycodeTests {
    @Test("RFC 3492 § 7.1 samples and list labels", arguments: [
        ("bcher-kva", "bücher"),
        ("55qx5d", "公司"),
        ("85x722f", "食狮"),
        ("ihqwcrb4cv8a8dqg056pqjye", "他们为什么不说中文"),
        ("egbpdaj6bu4bxfgehfvwxn", "ليهمابتكلموشعربي؟"),
        ("-> $1.00 <--", "-> $1.00 <-"),
    ])
    func decodes(encoded: String, decoded: String) {
        #expect(Punycode.decode(Substring(encoded)) == decoded)
    }

    @Test("invalid input decodes to nil", arguments: ["99999999999", "a!", "ü"])
    func invalid(encoded: String) {
        #expect(Punycode.decode(Substring(encoded)) == nil)
    }
}
