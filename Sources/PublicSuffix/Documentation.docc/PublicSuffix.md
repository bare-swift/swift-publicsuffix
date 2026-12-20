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

Hosts may use ACE (`xn--`) labels or Unicode labels; results keep the form
that was passed in. For arbitrary Unicode input, run `swift-idna`'s `toASCII`
first.

Per [RFC-0018](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0018-phase-13-anchor-internationalization.md),
this is Tranche 13A of Phase 13's internationalization wave.

## Topics

### Lookup

- ``PublicSuffix/publicSuffix(of:)``
- ``PublicSuffix/registrableDomain(of:)``
- ``PublicSuffix/isPublicSuffix(_:)``
