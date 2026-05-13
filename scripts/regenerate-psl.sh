#!/usr/bin/env bash
# Refresh Sources/PublicSuffix/PSLData.swift from the upstream Mozilla PSL.
# Run manually when the PSL version changes (typically 1-2x/year).
#
# Usage: ./scripts/regenerate-psl.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
URL="https://publicsuffix.org/list/public_suffix_list.dat"
OUT="$ROOT/Sources/PublicSuffix/PSLData.swift"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "Fetching PSL from $URL ..."
curl -fsSL "$URL" -o "$TMPDIR/psl.dat"

VERSION=$(grep -m1 '^// VERSION:' "$TMPDIR/psl.dat" | sed 's|// ||' || echo "VERSION: unknown")
COMMIT=$(grep -m1 '^// COMMIT:' "$TMPDIR/psl.dat" | sed 's|// ||' || echo "COMMIT: unknown")
SHA256=$(shasum -a 256 "$TMPDIR/psl.dat" | awk '{print $1}')

# Strip comments and blank lines.
grep -v '^//' "$TMPDIR/psl.dat" | grep -v '^[[:space:]]*$' > "$TMPDIR/stripped.txt"
STRIPPED_LINES=$(wc -l < "$TMPDIR/stripped.txt" | tr -d ' ')
STRIPPED_BYTES=$(wc -c < "$TMPDIR/stripped.txt" | tr -d ' ')

echo "Stripped: $STRIPPED_LINES lines, $STRIPPED_BYTES bytes"

{
  printf '// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception\n'
  printf '// Copyright (c) 2026 The bare-swift Project Authors.\n'
  printf '//\n'
  printf '// AUTO-GENERATED — do NOT edit by hand. Regenerate via:\n'
  printf '//   ./scripts/regenerate-psl.sh\n'
  printf '//\n'
  printf '// Source: https://publicsuffix.org/list/public_suffix_list.dat\n'
  printf '// %s\n' "$VERSION"
  printf '// %s\n' "$COMMIT"
  printf '// SHA256: %s\n' "$SHA256"
  printf '// Stripped: %s lines, %s bytes (comments + blanks removed).\n' "$STRIPPED_LINES" "$STRIPPED_BYTES"
  printf '//\n'
  printf '// PSL data is licensed under the Mozilla Public License 2.0 by Mozilla\n'
  printf '// and is copied verbatim (minus comments) from the upstream source above.\n'
  printf '// The surrounding Swift code is Apache 2.0 / LLVM-exception per bare-swift.\n'
  printf '\n'
  printf 'internal enum PSLData {\n'
  printf '    /// Stripped PSL text (comments + blanks removed). Each line is a\n'
  printf '    /// rule per <https://publicsuffix.org/list/>.\n'
  printf '    internal static let text: String = #"""\n'
  cat "$TMPDIR/stripped.txt"
  printf '"""#\n'
  printf '}\n'
} > "$OUT"

echo "Wrote $OUT"
echo "$VERSION"
echo "$COMMIT"
echo "SHA256: $SHA256"
