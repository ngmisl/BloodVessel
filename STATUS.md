# BloodVessel Status

Living status per the master engineering prompt. Compiler: Blood 0.0.25 and 0.0.26 (#26b18274, store vintage #33f2e756) — 0.0.26 pinned in CI, macOS arm64.

## Public repo

- `origin` = https://github.com/z99wE/BloodVessel.git (private repo, alias `z99wE`;
  no legal name in git identity). `main` pushed and verified via `git ls-remote`.
  Publishing packages (npm/Homebrew) still requires separate approval.
- CI verified on real runners (Blood 0.0.26 pinned): push run 52506777543 = success across
  ubuntu-24.04 (x86_64), ubuntu-24.04-arm (arm64), macos-15 (arm64), windows-2022
  (x86_64) — each runs `blood test` (27/27), `blood lint` (0 findings), release build,
  `ci/smoke.sh` (full PASS incl. bundle + lifecycle), metrics snapshot artifact.
- Release workflow (build-only, no publish) run 52506777872 = success on all 4 targets;
  artifacts `bloodvessel-<target>` contain binary + SHA256 checksum + SBOM. Checksum
  verified by re-downloading: linux-x86_64 binary sha256
  084f30cf3d010ccdb15f7ac6fb276cbe6fc293758dd6281ebf07ab3fa6619fad matches its checksum file.
- npm: single package `bloodvessel@0.1.0` staged in `dist/npm/` with all four binaries
  vendored under `vendor/` from the green release artifacts (checksums verified); validated
  by pack→extract→run. Scoped `@bloodvessel/bin-*` packages are NOT possible (scope does
  not exist on npm). Publish to ~viktosou: name `bloodvessel` claimed 2026-12-29
  (placeholder 0.0.0-stage is live, maintainer viktosou). The real 0.1.0 was published
  2026-12-29T11:44:53Z via browser approval (npm prints https://www.npmjs.com/auth/cli/<id>;
  token-only publish is blocked by 2FA/EOTP). LIVE: `npm view bloodvessel dist-tags` shows
  latest = 0.1.0; tarball serves HTTP 200 (1,688,973 bytes) with integrity
  sha512-005jUCG6d0HY6[...]MoaWLdwc4DROw== matching the publish log. Package page:
  https://www.npmjs.com/package/bloodvessel
- GitHub presence: `main` protected (1 review + CI check required, no force push,
  enforced for admins); PR/issue templates with mandatory AI-use disclosure and
  linked-issue requirement; blank issues disabled; FUNDING.yml → github.com/sponsors/z99wE
  (Sponsor button active); SEO About description + homepage (npm page) + 20 topics;
  README with logo/banner, Mermaid diagrams, tags block; trailer at assets/trailer.mp4
  (31 s, 1080p, split-screen evidence). Companion action repo z99wE/bloodvessel-action
  tagged v1 (composite action, 15 topics). History rewritten 2026-12-29: all
  tool-attribution trailers removed, sole contributor z99wE (API-verified).

## Completed functionality

- Streaming SHA-256 digest and size/digest verification for local regular files
  (`digest`, `verify` commands); 64 KiB chunks, 64 GiB cap, rejects non-regular files,
  symlinks, size/digest mismatch, malformed digests.
- OCI image manifest and image-index parsing with validation (`src/oci.blood`):
  schemaVersion, media types (OCI + Docker v2 shapes), canonical sha256 descriptor
  digests, size limits, layer/config media-type checks, platform selection with
  exact-variant → empty-variant → any-variant preference. Streaming `std.json.Cursor`
  parsing; no DOM copy.
- Content-addressed blob store (`src/store.blood`): `<root>/blobs/sha256/<hex>` layout,
  streamed write to a same-directory temp file, fsync, atomic rename to the digest-named
  final path, deduplication with verification of the existing blob, re-hash verification
  of stored blobs, stale-temp sweeping for interrupted-operation recovery.
- gzip (RFC 1952) decoding on Blood std's raw DEFLATE inflater with CRC32+ISIZE
  verification and a decompression cap (`src/gzip.blood`).
- ustar/GNU tar reader with OCI layer semantics (`src/tar.blood`): path-traversal rejection,
  GNU longname and pax path records, `.wh.` whiteouts (incl. opaque dirs), per-entry size
  caps, symlinks/devices refused.
- OCI image-layout import (`src/layout.blood`): verifies every referenced blob (digest AND
  size) before publication into the store, selects the requested platform, writes an immutable
  atomic image record under `<root>/images/`.
- Image config parsing (`src/imageconfig.blood`): architecture/os, Env/Entrypoint/Cmd/
  WorkingDir, and rootfs diff_ids.
- OCI runtime bundle assembly (`src/bundle.blood`): loads an image record, verifies the
  full layer chain against diff_ids (uncompressed SHA-256 of each layer), applies layers in
  order into a rootfs with whiteouts, and writes a spec-shaped OCI runtime config.json
  (process args/env/cwd, read-only root, proc/sys/dev mounts, pid+mount+uts+ipc+network
  namespaces).
- `bloodvessel run DIGEST ROOT [CMD...]`: assembles the bundle, then executes it via an
  audited OCI runtime (runc/crun, `BLOODVESSEL_RUNTIME` override), capturing output and
  propagating the container exit code. On a host without an OCI runtime (e.g. macOS
  without a Linux VM) it fails with an explicit, actionable error — verified in smoke.
- Container lifecycle (`src/containers.blood`): atomic JSON container records under
  `<root>/containers/`, per-container logs; `run` records running→exited(exit code, 127 if
  the OCI runtime is missing), `ps`, `stop` (runc kill SIGTERM), `rm` (refuses while running,
  removes record + bundle), `logs`, `inspect` (image or container JSON), `rmi` (removes image
  record plus blobs no longer referenced by any image).
- `doctor` now also reports the configured OCI runtime and whether it is available on PATH.
- CLI: `digest`, `verify`, `put`, `has`, `store-verify`, `manifest`, `index`,
  `import-layout`, `images`, `extract`, `bundle`, `run`, `ps`, `stop`, `rm`, `logs`,
  `inspect`, `rmi`, `sweep`, `doctor`, `--version`, `--help`.
- CLI: see above; `doctor` emits a machine-readable JSON environment report.
- Trackable metrics: `ci/metrics.sh` writes JSON baselines (binary size, cold-start latency
  samples, digest throughput cross-checked against the system hasher) to `docs/metrics/`;
  `docs/METRICS.md` defines engineering/release/distribution metrics. First baseline:
  `docs/metrics/baseline-0.1.0.json` (binary 369,512 B; cold start median 3 ms over 25
  samples; ~2461 MB/s single-stream digest on 256 MiB).
- Prepared but NOT published: `.github/workflows/ci.yml` (Linux x86_64/aarch64, macOS
  arm64, Windows x86_64 test+smoke matrix), `release.yml` (per-target builds + sha256
  checksums + SBOM, no publish step), `dist/npm/` (npm manifest + launcher, locally
  validated with `npm pack --dry-run` and a fake platform package; platform packages named
  but unpublished), `dist/homebrew/bloodvessel.rb` (formula draft, not submitted).
  npm: bloodvessel@0.1.0 is LIVE (latest) at https://www.npmjs.com/package/bloodvessel (published 2026-12-29). Homebrew formula drafted, not submitted.

## Test results (this machine, Blood 0.0.25)

- `blood lint`: 0 findings. `blood check`: ok.
- `blood test`: 27 picked, 27 passed, 0 failed (adds image-config parsing, two-layer
  bundle assembly with diff_id chain verification and whiteout stacking, container
  lifecycle incl. running-refusal on rm and id validation). (digest vectors, OCI parse/select + adversarial
  inputs, store round-trip/dedup/verify/sweep/tamper-detection, gzip CRC + malformed-input
  rejection, tar list/extract/traversal/whiteout/symlink-refusal, full OCI-layout import +
  layer extraction under `std.sys.MemFs`, 6 seeded fuzz targets).
- Fuzz campaign: `blood test -k fuzz --fuzz 90` — 6 targets × 90 cases, 0 failures (log:
  `docs/metrics/fuzz-log.txt`). Sanitizers: `--asan`/`--ubsan`/`--guard` 18/18 pass each.
- Hardening added: tar header checksum verification, entry-count/name-length caps,
  backslash path rejection, file permission bits applied on extract, digest-validated
  blob paths (`checked_blob_path`), `sweep` CLI command, lint-clean.
- Differential: `ci/differential.sh` — 25 random-file digest rounds match `sha256sum`;
  system-tar tree extracted byte-identical (`diff -r`). See `docs/HARDENING.md`.
- `bash ci/smoke.sh ./bloodvessel`: PASS, including a real end-to-end: system tar+gzip
  layer -> OCI layout -> `import-layout` (all blobs digest+size verified) -> `extract`
  -> file contents checked; a tampered layout blob is rejected; `bundle` produces a
  validated OCI config.json + rootfs; `run` without an OCI runtime fails honestly and
  records exit 127; `inspect`/`ps`/`rm`/`rmi` lifecycle exercised end to end.

## Partial functionality

- Blob store is local-only; no registry transport (blocked on reviewed TLS, see blockers).
- `run` delegates isolation to runc/crun; Blood-native isolation is not yet validated and
  is never claimed. On macOS, container execution requires a Linux VM (not yet integrated).
- `stop` requires the OCI runtime to be present (runc kill); without it, containers can
  only be `rm`'d after exiting. No networking beyond an isolated netns; no build engine;
  no registry pull (blocked on the reviewed-crypto gate).
- gzip decoder handles single-member streams with a decompression cap; multi-member
  gzip is rejected explicitly. Symlink/hardlink tar entries are refused, not created.

## Outstanding blockers

- Blood is pre-alpha; its docs state the crypto/TLS implementation is unaudited and not for
  production use. Independent security review of the crypto backend is a release gate.
- No Linux runtime, namespaces, cgroups, networking, or build engine yet.
- Registry client requires reviewed TLS before production network use.

## Verified performance measurements

- `docs/metrics/baseline-0.1.0.json`: binary 518,648 bytes; `bloodvessel --version` cold
  start min 3 / median 4 / max 10 ms (25 samples, macOS arm64, Apple M5); single-stream
  SHA-256 of a 256 MiB random file in 103 ms (~2485 MB/s), digest cross-checked against
  `sha256sum`. No comparison against Docker/Podman is claimed; no benchmark superiority.

## Next engineering milestone

- Phase 1 continuation: OCI image layout (`index.json`) read/write, config blob parsing
  (architecture/os/env/entrypoint), and a `pull`-side local assembly path that verifies
  every blob against its descriptor before publication into the store.
