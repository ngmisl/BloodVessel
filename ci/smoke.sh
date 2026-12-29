#!/usr/bin/env bash
set -euo pipefail
BIN="${1:-./bloodvessel}"
step() { echo "smoke: $*" >&2; }
step "binary sanity"
"$BIN" --version
W="bv-smoke-$$"
mkdir -p "$W"
trap 'rm -rf "$W"' EXIT
reject() {
  if "$@" >"$W/rejected.out" 2>"$W/rejected.err"; then
    echo "unexpected success: $*" >&2
    exit 1
  fi
}
step "digest vectors"
printf abc > "$W/abc"
D=sha256:ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
E=sha256:e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
test "$("$BIN" digest "$W/abc")" = "$D 3"
test "$("$BIN" verify "$W/abc" "$D" 3)" = "verified $D 3"
: > "$W/empty"
test "$("$BIN" digest "$W/empty")" = "$E 0"
reject "$BIN" verify "$W/abc" "$D" 4
reject "$BIN" verify "$W/abc" "$E" 3
reject "$BIN" verify "$W/abc" 'sha256:../bad' 3
reject "$BIN" verify "$W/abc" "$D" -1
reject "$BIN" digest "$W/missing"
reject "$BIN" digest "$W"
if ln -s "$W/abc" "$W/link" 2>/dev/null; then
  reject "$BIN" digest "$W/link"
fi
if command -v mkfifo >/dev/null; then
  mkfifo "$W/pipe"
  reject "$BIN" digest "$W/pipe"
fi
reject "$BIN" nonsense
if command -v dd >/dev/null && [ -e /dev/urandom ]; then
  dd if=/dev/urandom of="$W/large" bs=65536 count=128 2>/dev/null
else
  # portable fallback: repeat a pattern to 8 MiB
  for i in $(seq 128); do for j in $(seq 1024); do printf 'bloodvessel-0123456789abcdef-0123456789abcdef-0123456789abcdef-0123456789abcdef' >> "$W/large"; done; done
fi
if command -v sha256sum >/dev/null; then
  HEX=$(sha256sum "$W/large" | awk '{print $1}')
else
  HEX=$(shasum -a 256 "$W/large" | awk '{print $1}')
fi
test "$("$BIN" digest "$W/large")" = "sha256:$HEX 8388608"
"$BIN" verify "$W/large" "sha256:$HEX" 8388608 >/dev/null
step "blob store"
# content-addressed blob store round trip
STORE="$W/store"
test "$("$BIN" put "$W/abc" "$STORE")" = "stored $D 3"
test "$("$BIN" has "$D" "$STORE")" = "present"
test "$("$BIN" has "$E" "$STORE")" = "absent"
test "$("$BIN" store-verify "$D" "$STORE")" = "verified $D 3"
test "$(cat "$STORE/blobs/sha256/${D#sha256:}")" = "abc"
reject "$BIN" store-verify "$E" "$STORE"
reject "$BIN" has 'sha256:nope' "$STORE"
step "oci parse"
# OCI manifest parsing
CFG=$(printf '{}' | sha256sum | awk '{print $1}')
LAYER_D=$D
cat > "$W/manifest.json" <<EOF
{"schemaVersion":2,"mediaType":"application/vnd.oci.image.manifest.v1+json","config":{"mediaType":"application/vnd.oci.image.config.v1+json","digest":"sha256:$CFG","size":2},"layers":[{"mediaType":"application/vnd.oci.image.layer.v1.tar+gzip","digest":"$LAYER_D","size":3}]}
EOF
"$BIN" manifest "$W/manifest.json" > "$W/manifest.out"
grep -q "^config sha256:$CFG 2$" "$W/manifest.out"
grep -q "^layers 1$" "$W/manifest.out"
grep -q "^layer $D 3 application/vnd.oci.image.layer.v1.tar+gzip$" "$W/manifest.out"
printf '{"schemaVersion":2,"config":{"mediaType":"application/vnd.oci.image.config.v1+json","digest":"sha256:ZZ","size":2},"layers":[]}' > "$W/bad.json"
reject "$BIN" manifest "$W/bad.json"
# image index platform selection
cat > "$W/index.json" <<EOF
{"schemaVersion":2,"mediaType":"application/vnd.oci.image.index.v1+json","manifests":[{"mediaType":"application/vnd.oci.image.manifest.v1+json","digest":"$D","size":3,"platform":{"os":"linux","architecture":"amd64"}},{"mediaType":"application/vnd.oci.image.manifest.v1+json","digest":"$E","size":0,"platform":{"os":"linux","architecture":"arm64","variant":"v8"}}]}
EOF
test "$("$BIN" index "$W/index.json" linux arm64)" = "selected $E 0"
test "$("$BIN" index "$W/index.json" linux amd64)" = "selected $D 3"
reject "$BIN" index "$W/index.json" windows amd64
# doctor emits machine-readable JSON with expected platform fields
"$BIN" doctor > "$W/doctor.out"
grep -q '"tool":"bloodvessel"' "$W/doctor.out"
grep -q '"store_writable":true' "$W/doctor.out"
step "layout e2e"
# end-to-end: build a real OCI layout with system tools, import, extract, verify
R="$W/rootfs"
mkdir -p "$R/etc"
printf 'hello from layer\n' > "$R/etc/motd"
tar -C "$R" --format=ustar -cf "$W/layer.tar" etc
UD=$("$BIN" digest "$W/layer.tar"); UDIG=${UD%% *}   # diff_id = digest of the UNCOMPRESSED tar
if command -v gzip >/dev/null; then gzip -k -f "$W/layer.tar"; LAYER="$W/layer.tar.gz"; LMT="application/vnd.oci.image.layer.v1.tar+gzip"; else LAYER="$W/layer.tar"; LMT="application/vnd.oci.image.layer.v1.tar"; fi
LD=$("$BIN" digest "$LAYER")
LDIG=${LD%% *}; LSIZE=${LD##* }
cat > "$W/config.json" <<EOF
{"architecture":"amd64","os":"linux","config":{"Env":["PATH=/usr/bin"],"Cmd":["/bin/sh"]},"rootfs":{"type":"layers","diffIds":["$UDIG"]}}
EOF
CD=$("$BIN" digest "$W/config.json"); CDIG=${CD%% *}; CSIZE=${CD##* }
cat > "$W/manifest.json" <<EOF
{"schemaVersion":2,"mediaType":"application/vnd.oci.image.manifest.v1+json","config":{"mediaType":"application/vnd.oci.image.config.v1+json","digest":"$CDIG","size":$CSIZE},"layers":[{"mediaType":"$LMT","digest":"$LDIG","size":$LSIZE}]}
EOF
MD=$("$BIN" digest "$W/manifest.json"); MDIG=${MD%% *}; MSIZE=${MD##* }
L="$W/layout"
mkdir -p "$L/blobs/sha256"
printf '{"imageLayoutVersion":"1.0.0"}' > "$L/oci-layout"
cat > "$L/index.json" <<EOF
{"schemaVersion":2,"mediaType":"application/vnd.oci.image.index.v1+json","manifests":[{"mediaType":"application/vnd.oci.image.manifest.v1+json","digest":"$MDIG","size":$MSIZE,"platform":{"os":"linux","architecture":"amd64"}}]}
EOF
cp "$LAYER" "$L/blobs/sha256/${LDIG#sha256:}"
cp "$W/config.json" "$L/blobs/sha256/${CDIG#sha256:}"
cp "$W/manifest.json" "$L/blobs/sha256/${MDIG#sha256:}"
test "$("$BIN" import-layout "$L" "$STORE" linux amd64)" = "imported $MDIG layers=1 os=linux arch=amd64"
test "$("$BIN" images "$STORE")" = "$MDIG"
"$BIN" extract "$LDIG" "$STORE" "$W/rootfs-out" > "$W/extract.out"
grep -q "^extracted $LDIG entries=" "$W/extract.out"
grep -q "whiteouts=0$" "$W/extract.out"
test "$(cat "$W/rootfs-out/etc/motd")" = "hello from layer"
# corrupted layout blob is rejected
cp "$LAYER" "$L/blobs/sha256/${LDIG#sha256:}"
printf 'tampered' >> "$L/blobs/sha256/${LDIG#sha256:}"
reject "$BIN" import-layout "$L" "$W/store2" linux amd64
step "bundle"
# bundle: assemble rootfs + OCI runtime config.json from the imported image
"$BIN" bundle "$MDIG" "$STORE" "$W/bundle" > "$W/bundle.out"
grep -q "^bundle $MDIG entries=" "$W/bundle.out"
test "$(cat "$W/bundle/rootfs/etc/motd")" = "hello from layer"
grep -q '"ociVersion":"1.0.0"' "$W/bundle/config.json"
grep -q '"root":{"path":"rootfs","readonly":true}' "$W/bundle/config.json"
grep -q '"terminal":false' "$W/bundle/config.json"
grep -q '"destination":"/proc"' "$W/bundle/config.json"
grep -q '"type":"pid"' "$W/bundle/config.json"
grep -q '"type":"network"' "$W/bundle/config.json"
step "run failure mode"
# run without an OCI runtime must fail with an actionable error, not a fake success
if "$BIN" run "$MDIG" "$STORE" /bin/true >"$W/run.out" 2>"$W/run.err"; then
  echo "run unexpectedly succeeded without an OCI runtime" >&2; exit 1
fi
# on hosts with runc installed (e.g. Linux CI runners) the runtime's own error is fine too;
# what must NOT happen is a silent success or a crash without any diagnostic
test -s "$W/run.err" || { echo "run failed with empty stderr (crash?)" >&2; exit 1; }
grep -qE "OCI runtime|runc|container" "$W/run.err" || { echo "run failed without a diagnostic:" >&2; cat "$W/run.err" >&2; exit 1; }
step "lifecycle"
# inspect prints the image record as JSON
"$BIN" inspect "$STORE" "$MDIG" > "$W/inspect.out"
grep -q "\"manifest\":\"$MDIG\"" "$W/inspect.out"
# the failed run above left an exited(127) record; rm cleans it, then ps is empty
"$BIN" ps "$STORE" | grep -qE " exited [0-9]+"
"$BIN" rm "$STORE" bv-${MDIG#sha256:} >/dev/null
test -z "$("$BIN" ps "$STORE")"
reject "$BIN" rm "$STORE" bv-${MDIG#sha256:}
# rmi removes the image record and its now-unreferenced blobs
"$BIN" rmi "$STORE" "$MDIG" > "$W/rmi.out"
grep -q "^removed $MDIG blobs=" "$W/rmi.out"
test ! -f "$STORE/images/${MDIG#sha256:}"
test ! -f "$STORE/blobs/sha256/${LDIG#sha256:}"
test -z "$("$BIN" images "$STORE")"
reject "$BIN" rmi "$STORE" "$MDIG"
# doctor reports runtime availability as a boolean field
"$BIN" doctor | grep -q '"oci_runtime_available":'
printf 'PASS: native CLI, standard vectors, multi-chunk digest, malformed input, file-type and mismatch rejection, blob store round trip, OCI manifest and index parsing, doctor JSON report, OCI layout import + layer extraction end to end, OCI bundle assembly + config.json validation, run failure mode is honest, inspect/ps/rmi lifecycle\n'
