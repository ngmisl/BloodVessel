# Hardening evidence

All results below were produced by running the commands shown, on Blood 0.0.25
(store vintage #e480e909), macOS arm64. Raw logs: `docs/metrics/fuzz-log.txt`.

## Adversarial unit tests (in `src/*.blood`, run by `blood test` — 24/24 pass, `blood lint` 0 findings)

- **tar**: every header checksum verified (corrupted header rejected); oversized declared
  entry size → fail closed; GNU base-256 size encoding → fail closed; path traversal
  (`../`, absolute, `C:/`, empty, backslash) → rejected; entry-count cap (1M) and name
  length cap (4 KiB) as DoS guards; whiteout file removal and opaque-dir clearing verified;
  symlink entries refused; fifo/device entries ignored (never created); extracted files get
  their tar permission bits applied.
- **gzip**: bad magic, reserved flags, truncated header/trailer, CRC32 corruption,
  decompression over the cap (zip-bomb guard), and trailing garbage after a member → all
  rejected with typed errors.
- **OCI manifest/index**: deep nesting (depth limit), string/negative/oversized `size`,
  path-traversal digests, empty input → all rejected.
- **store**: in-place tampering of a stored blob detected by `verify_stored`; digest
  strings with `..` rejected at path construction (`checked_blob_path` returns None for any
  non-canonical digest, so a hostile digest can never influence a filesystem path);
  interrupted-write temp files removed by `sweep` (wired into the CLI).

## Fuzzing

`blood test -k fuzz --fuzz 90`: 6 seeded parser targets × 90 cases, 0 failures
(coverage edges recorded per target in the log). Targets: tar list, tar extract path-safety
invariant, gzip, manifest, index, digest validator.

## Sanitizers

`blood test --asan`, `--ubsan`, `--guard`: 18/18 non-tape tests pass under each
(tape-based fuzz tests are VM-only and excluded from sanitizer lanes).

## Differential testing

`ci/differential.sh`: 25 rounds of random files (0–300 KB) — `bloodvessel digest` matches
`sha256sum` exactly, and store→verify round-trips; plus a 20-file random tree archived by
system `tar` and extracted by `bloodvessel extract` matches byte-for-byte (`diff -r`).

## CLI end-to-end

`ci/smoke.sh`: standard vectors, malformed-input rejection, blob store round trip, OCI
manifest/index parsing, doctor JSON, full OCI-layout import + gzip layer extraction, and
rejection of a tampered layout blob.

## Known limits (honest list)

- gzip decoder: single-member streams only, decompression capped (64 GiB at the CLI layer;
  fuzz-tested at 64 KiB cap).
- tar: headers with invalid checksums are rejected; no symlink/hardlink creation; no
  ownership/uid mapping yet.
- tar: symlinks/hardlinks refused rather than created; no ownership/permission mapping yet.
- No registry transport (blocked on reviewed crypto/TLS); no runtime/namespaces yet.
