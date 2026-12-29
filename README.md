# BloodVessel

An experimental native Blood container engine project. Independent of Anomaly, Docker and BloodKit.

## Current slice

The executable implements streaming SHA-256 content identification and size/digest verification for local regular files, OCI/Docker manifest and index parsing with platform selection, a local content-addressed blob store (`<root>/blobs/sha256/<hex>`) with atomic publication, deduplication, verification and interrupted-write recovery, gzip (RFC 1952) decoding with CRC32 verification, ustar/GNU tar layer extraction with path-traversal rejection and OCI whiteouts, and verified OCI image-layout import (`import-layout`) that checks every blob's digest and size before publishing it into the store. No Docker or shell subprocess is invoked by the executable. It is not yet a container runtime.

```sh
blood test
blood check
blood lint
blood build --release
./bloodvessel digest ./layer.tar
./bloodvessel verify ./layer.tar sha256:YOUR_64_LOWERCASE_HEX_DIGEST SIZE_BYTES
./bloodvessel put ./layer.tar /tmp/bv-store
./bloodvessel has sha256:DIGEST /tmp/bv-store
./bloodvessel store-verify sha256:DIGEST /tmp/bv-store
./bloodvessel manifest ./manifest.json
./bloodvessel index ./index.json linux arm64
./bloodvessel doctor
./bloodvessel import-layout ./layout-dir /tmp/bv-store linux arm64
./bloodvessel images /tmp/bv-store
./bloodvessel extract sha256:LAYER_DIGEST /tmp/bv-store /tmp/rootfs
bash ci/smoke.sh ./bloodvessel
bash ci/metrics.sh ./bloodvessel docs/metrics/baseline.json
```

Hardening evidence (adversarial tests, fuzz campaign, sanitizers, differential testing) is in [docs/HARDENING.md](docs/HARDENING.md). Success metrics are defined in [docs/METRICS.md](docs/METRICS.md) and measured into machine-readable JSON under `docs/metrics/`. Nothing is published (no npm/Homebrew/release) without explicit approval; distribution counters start existing only when a real release is approved. Packaging is prepared and locally validated under `dist/` (see `dist/README.md`).

Compiler tested: Blood 0.0.25. CLI output includes the canonical digest and byte size. The hasher works in 64 KiB chunks and rejects non-regular files, final-component symlinks, size mismatches and malformed digests. Maximum supported blob length is 64 GiB.

## Status and limitations

- Local blob verification: implemented and smoke-tested on macOS arm64.
- OCI/Docker manifest and index parsing with validation and platform selection: implemented and tested.
- Content-addressed blob store with atomic publish, dedup, verification, temp sweep: implemented and tested.
- Registry transport: not implemented (blocked on a reviewed crypto/TLS backend).
- Container execution: `run` assembles a verified rootfs and OCI runtime bundle and delegates isolation to runc/crun (Linux); on macOS a Linux VM is required (not yet integrated). Container lifecycle implemented: `ps`, `stop`, `rm`, `logs`, `inspect`, `rmi`. Not yet: `build`, registry `pull`/`push` (blocked on reviewed TLS), macOS VM integration.
- No claim of OCI conformance or Docker compatibility.
- Blood is pre-alpha. Its own documentation states the crypto and TLS implementation is unaudited and not for production use. A reviewed cryptographic backend and independent security review are release gates.
- The input must be stable throughout verification. Length checks do not detect all concurrent same-length mutations. No storage publication or extraction is performed.

See [engineering roadmap](docs/architecture.md). No benchmark superiority is claimed.
