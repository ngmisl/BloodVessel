#!/usr/bin/env bash
# Differential test: BloodVessel digest/extract vs system sha256sum/tar on random inputs.
set -euo pipefail
BIN="${1:-./bloodvessel}"
ROUNDS="${2:-25}"
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
for i in $(seq "$ROUNDS"); do
  SZ=$(( (RANDOM * 32768 + RANDOM) % 300000 ))
  F="$W/f$i"
  dd if=/dev/urandom of="$F" bs=1 count="$SZ" 2>/dev/null
  GOT=$("$BIN" digest "$F")
  if command -v sha256sum >/dev/null; then REF=$(sha256sum "$F"); else REF=$(shasum -a 256 "$F"); fi
  WANT="sha256:${REF%% *} $SZ"
  if [ "$GOT" != "$WANT" ]; then echo "MISMATCH round $i: got $GOT want $WANT" >&2; exit 1; fi
  # round-trip through the store and extract a tar built by system tar
  "$BIN" put "$F" "$W/store" >/dev/null
  "$BIN" store-verify "${GOT%% *}" "$W/store" >/dev/null
done
# differential on tar extraction: random file tree, system tar vs bloodvessel extract
mkdir -p "$W/tree/a/b"
for i in $(seq 20); do dd if=/dev/urandom of="$W/tree/a/f$i" bs=1 count=$((RANDOM % 5000 + 1)) 2>/dev/null; done
tar -C "$W/tree" --format=ustar -cf "$W/tree.tar" a
TAR_DIG=$("$BIN" digest "$W/tree.tar")
"$BIN" put "$W/tree.tar" "$W/store" >/dev/null
"$BIN" extract "${TAR_DIG%% *}" "$W/store" "$W/out" >/dev/null
diff -r "$W/tree/a" "$W/out/a"
echo "PASS: $ROUNDS random-file digest/store/verify rounds match system sha256; system-tar extraction matches byte-for-byte (diff -r)"
