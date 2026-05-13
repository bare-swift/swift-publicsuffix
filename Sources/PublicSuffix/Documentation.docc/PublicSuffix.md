# ``PublicSuffix``

Mozilla Public Suffix List (PSL) longest-match lookup — Sendable, Foundation-free.

## Overview

`PublicSuffix` answers two questions about a hostname:

- **Public suffix:** the longest matching entry in the Mozilla PSL.
  E.g. `www.example.co.uk` → `co.uk`.
- **Registrable domain:** the public suffix plus one more label.
  E.g. `www.example.co.uk` → `example.co.uk`.

```swift
import PublicSuffix

PublicSuffix.publicSuffix(of: "www.example.co.uk")      // "co.uk"
PublicSuffix.registrableDomain(of: "www.example.co.uk") // "example.co.uk"
PublicSuffix.isPublicSuffix("co.uk")                    // true
```

v0.1 is ASCII-only. For Unicode hostnames, run `swift-idna`'s `toASCII`
first (Tranche 13B of Phase 13).

Per [RFC-0018](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0018-phase-13-anchor-internationalization.md),
this is Tranche 13A of Phase 13's internationalization wave.

## Topics

### Lookup

- ``PublicSuffix/publicSuffix(of:)``
- ``PublicSuffix/registrableDomain(of:)``
- ``PublicSuffix/isPublicSuffix(_:)``
