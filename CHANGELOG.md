# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [1.0.1] - 2026-12-25

### Fixed

- Lookups are linear in the length of the host. They used to try every suffix of the host, so a 1 MiB host of one-letter labels took minutes; now only as many trailing labels as the longest rule has are looked at, and `xn--` labels over 63 bytes (which match no rule) are not decoded. Results are unchanged. Found by the hostile-input probe ([RFC-0059](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0059-hostile-input-probe.md)).

## [1.0.0] - 2026-12-20

First stable release under the bare-swift stability policy (docs/stability.md). The public API is unchanged from the last 0.x release.

### Fixed
- Hosts with `xn--` labels now match the list's internationalized rules, which are written in Unicode. `registrableDomain(of: "www.xn--85x722f.xn--55qx5d.cn")` returned `nil` and now returns `xn--85x722f.xn--55qx5d.cn`; results keep the form that was passed in.
- A host with a leading dot (`.example.com`) has no public suffix or registrable domain, as the list's tests require. Before, the leading dot was ignored.

### Added
- The list's own `tests/test_psl.txt` (78 checks) runs as a test suite, as the `publicsuffix` crate's does (stability criterion S1).

### Changed
- CI now checks API stability against the latest tag on every pull request.
- Minimum toolchain raised to Swift 6.4 (`swift-tools-version: 6.4`), per [RFC-0044](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0044-swift-6.4-toolchain-floor.md). CI now builds and tests on Swift 6.4 on macOS and Linux. No source or API changes.

## [0.1.0] - 2026-05-13

### Added
- `PublicSuffix.publicSuffix(of host: String) -> String?` — longest matching PSL suffix.
- `PublicSuffix.registrableDomain(of host: String) -> String?` — public suffix + one more label.
- `PublicSuffix.isPublicSuffix(_ candidate: String) -> Bool` — exact suffix query.
- Embedded Mozilla PSL data (~140 KiB stripped) in `Sources/PublicSuffix/PSLData.swift`.
- `scripts/regenerate-psl.sh` manual data refresh.
- Internal `Rule` enum (`normal` / `wildcard` / `exception`) + `PSL.parse` + `PSL.longestMatch`.
- 33 tests across 5 suites: PSL parser (6 tests), longestMatch algorithm (11 tests), PSLData smoke (3 tests), public API (12 tests covering lowercase + trailing-dot + empty handling), Mozilla canonical vectors (49 parametrized cases).

### Dependencies
**None.** No swift-bytes, no Foundation, no swift-crypto.

### Source attribution
- PSL data (`Sources/PublicSuffix/PSLData.swift`) is derived verbatim (minus comments) from Mozilla's `https://publicsuffix.org/list/public_suffix_list.dat`, licensed under MPL 2.0. See NOTICE.
- The Swift code is clean-room — PSL has no RFC; the canonical spec is the Mozilla source.

### Limitations (out of scope for v0.1)
- Automated PSL update workflow (manual `scripts/regenerate-psl.sh`).
- ICANN vs PRIVATE differentiation (merged).
- Unicode hostnames (ASCII-only; compose with swift-idna).
- IP address detection.
