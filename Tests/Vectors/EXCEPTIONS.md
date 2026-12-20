# Test-parity exceptions

Per [RFC-0002](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0002-test-parity-policy.md), this file records how the tests differ from upstream.

## Source: publicsuffix (test vectors: the list's `tests/test_psl.txt`)

The `publicsuffix` crate and every other PSL implementation check themselves against the list's own `tests/test_psl.txt` (CC0). All 78 active `checkPublicSuffix` lines are generated into `Tests/PublicSuffixTests/PSLTestVectors.swift` and pass.

Not ported:

- The four commented-out upstream checks for the non-Internet `local` TLD; upstream disables them too.
- The crate's own API tests for options this package does not have (ICANN-only vs private sections, a caller-supplied list). The README lists those as out of scope.
