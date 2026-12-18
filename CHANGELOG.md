# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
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
