# swift-publicsuffix

Mozilla Public Suffix List (PSL) longest-match lookup — Sendable, Foundation-free.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem.

## Install

```swift
.package(url: "https://github.com/bare-swift/swift-publicsuffix.git", from: "0.1.0")
```

```swift
.product(name: "PublicSuffix", package: "swift-publicsuffix")
```

## Usage

```swift
import PublicSuffix

PublicSuffix.publicSuffix(of: "www.example.co.uk")      // "co.uk"
PublicSuffix.registrableDomain(of: "www.example.co.uk") // "example.co.uk"
PublicSuffix.isPublicSuffix("co.uk")                    // true
```

## Public API

- `PublicSuffix.publicSuffix(of host: String) -> String?`
- `PublicSuffix.registrableDomain(of host: String) -> String?`
- `PublicSuffix.isPublicSuffix(_ candidate: String) -> Bool`

No error enum — non-match is a valid `nil` result.

## Algorithm

Standard Mozilla PSL algorithm per <https://publicsuffix.org/list/>:

1. Match `host` against all PSL rules.
2. Exception rules (`!city.kobe.jp`) take precedence.
3. Else the longest matching rule (most labels) wins. Wildcard rules
   (`*.foo`) count as one-deeper than `foo`.
4. If nothing matches, the default rule is `*` (public suffix = TLD).

Input is lowercased; a trailing dot (DNS root form) is stripped.

## ASCII-only

v0.1 is ASCII-only. For Unicode hostnames, run swift-idna's `toASCII`
first (Tranche 13B; lands separately).

## Dependencies

**None.** No swift-bytes, no Foundation, no swift-crypto. Pure PSL data + clean-room Swift.

## Data source

The PSL data is embedded in `Sources/PublicSuffix/PSLData.swift`, copied
from <https://publicsuffix.org/list/public_suffix_list.dat>. The data is
licensed under the Mozilla Public License 2.0 (see [NOTICE](./NOTICE)).

To refresh from upstream:

```bash
./scripts/regenerate-psl.sh
```

(Run when the PSL version changes — typically 1-2x/year.)

## Out of scope for v0.1

- **Automated PSL update workflow.** v0.2+ if there's demand.
- **ICANN vs PRIVATE differentiation.** Treated uniformly in v0.1.
- **Unicode hostnames.** ASCII-only; compose with swift-idna.
- **IP address detection.** PSL doesn't apply to IPs; callers handle that.

## Documentation

Full DocC: <https://bare-swift.github.io/swift-publicsuffix/>

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).

The embedded PSL data is Mozilla Public License 2.0.
