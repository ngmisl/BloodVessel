<p align="center">
  <img src="assets/banner.svg" alt="BloodVessel" width="720"/>
</p>

<p align="center">
  <a href="assets/trailer.mp4"><img src="assets/trailer.gif" alt="BloodVessel trailer — side-by-side verification evidence" width="720"/></a>
</p>

<p align="center">
  <a href="https://www.npmjs.com/package/bloodvessel"><img src="https://img.shields.io/npm/v/bloodvessel?label=npm&color=c1122f" alt="npm version"/></a>
  <a href="https://www.npmjs.com/package/bloodvessel"><img src="https://img.shields.io/npm/dm/bloodvessel?color=c1122f" alt="npm downloads"/></a>
  <a href="https://github.com/z99wE/BloodVessel/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/z99wE/BloodVessel/ci.yml?label=CI&color=2ea043" alt="CI"/></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="License"/></a>
  <img src="https://img.shields.io/badge/language-Blood-c1122f" alt="Written in Blood"/>
  <a href="https://ngmisl.github.io/awesome-blood/"><img src="https://img.shields.io/badge/Awesome-Blood-7a1f2b" alt="Awesome Blood"/></a>
</p>

<p align="center"><b>BloodVessel</b> is a native container <b>trust engine</b> written entirely in <a href="https://bloodlang.org">Blood</a> —<br/>
it verifies, stores and assembles container images as <b>one ~0.8&nbsp;MB static binary</b> in <b>2,012 lines of code</b>, <b>~5&nbsp;ms</b> cold start.<br/>
An alternative to <b>shell pipelines (tar + sha256sum + cp glue)</b> and <b>daemon-based container stacks</b> for the verify-and-store layer.</p>

<p align="center">
  ▶ <a href="assets/trailer.mp4"><b>Watch the trailer</b></a> ·
  <a href="https://www.npmjs.com/package/bloodvessel"><b>npm package</b></a> ·
  <a href="docs/architecture.md"><b>Architecture</b></a> ·
  <a href="docs/HARDENING.md"><b>Hardening evidence</b></a> ·
  <a href="docs/METRICS.md"><b>Metrics</b></a>
</p>

---

## Why BloodVessel

Most container tooling is a stack of daemons, interpreted glue and megabytes of dependencies. When CI needs to verify and store an image layer, the default is shell glue — `tar`, `sha256sum`, `cp` into a directory — where nothing is content-addressed and the copy is never re-verified. BloodVessel replaces that layer with one small native executable: every blob is digest-addressed, atomically published, and re-hashed on read (`store-verify`). No Docker daemon, no shell subprocess, no interpreted glue. ▶ [The trailer shows the same layer.tar.gz handled both ways, side by side, with real output](assets/trailer.mp4).

| | BloodVessel | Typical daemon-based stack |
|---|---|---|
| Language | Blood (compiled, native) | Go/Rust + shell + config glue |
| Binary size | ~0.8 MB, single static file | 50–150 MB across multiple binaries |
| Cold start | ~5 ms median (25 samples, M5) | hundreds of ms–seconds (daemon) |
| Digest throughput | ~1,882 MB/s single stream (256 MiB workload) | comparable, but behind a daemon API |
| Source | 2,012 lines, 12 files | orders of magnitude more |
| Subprocesses | none | shells out for tar/gzip/registry |

All numbers are measured, not aspirational — see [docs/METRICS.md](docs/METRICS.md) and the machine-readable baseline in [docs/metrics/baseline-0.1.0.json](docs/metrics/baseline-0.1.0.json).

---

## Install

```sh
# npm (all major platforms: linux x64/arm64, macOS arm64, Windows x64)
npm install -g bloodvessel
bloodvessel --version

# from source (requires the Blood compiler)
git clone https://github.com/z99wE/BloodVessel.git
cd BloodVessel
blood build --release
./bloodvessel --help
```

Prebuilt release binaries with SHA-256 checksums and SBOMs are attached to [GitHub releases](https://github.com/z99wE/BloodVessel/releases).

---

## What it does

```mermaid
flowchart LR
    A["layer.tar / OCI layout"] --> B["digest<br/>streaming SHA-256"]
    B --> C["verify<br/>size + digest"]
    C --> D["put<br/>content-addressed store"]
    D --> E["blobs/sha256/&lt;hex&gt;<br/>atomic · dedup · verified"]
    A --> F["import-layout<br/>verify every blob"]
    F --> E
    E --> G["extract<br/>tar + gzip + whiteouts"]
    G --> H["rootfs"]
    E --> I["bundle + run<br/>OCI runtime bundle"]
```

- **Streaming SHA-256** content identification in 64 KiB chunks; rejects non-regular files, final-component symlinks, size mismatches, malformed digests. Max blob 64 GiB.
- **OCI/Docker manifest & index** parsing with validation and platform selection (`linux arm64`, …).
- **Content-addressed blob store** — `<root>/blobs/sha256/<hex>`, atomic publication, dedup, verification, interrupted-write recovery (`store-verify`, `sweep`).
- **gzip (RFC 1952)** decoding with CRC32 verification; **ustar/GNU tar** extraction with path-traversal rejection and OCI whiteout handling.
- **Verified OCI image-layout import** — every blob's digest and size checked before it enters the store.
- **Container lifecycle** — `run` assembles a verified rootfs + OCI runtime bundle; `ps`, `stop`, `rm`, `logs`, `inspect`, `rmi`. Isolation delegates to runc/crun on Linux.

### Command map

```mermaid
flowchart TB
    subgraph INGEST["ingest & trust"]
        digest["digest"] --> verify["verify"]
        put["put"] --> has["has"]
        storev["store-verify"] --> sweep["sweep"]
    end
    subgraph OCI["oci images"]
        manifest["manifest"] --> index["index"]
        layout["import-layout"] --> images["images"] --> rmi["rmi"]
    end
    subgraph RUN["containers"]
        extract["extract"] --> bundle["bundle"] --> run["run"]
        run --> ps["ps"] & stop["stop"] & rm["rm"] & logs["logs"] & inspect["inspect"]
    end
    INGEST --> OCI --> RUN
```

```sh
bloodvessel digest ./layer.tar
bloodvessel verify ./layer.tar sha256:YOUR_64_HEX SIZE_BYTES
bloodvessel put ./layer.tar /tmp/bv-store
bloodvessel store-verify sha256:DIGEST /tmp/bv-store
bloodvessel import-layout ./layout-dir /tmp/bv-store linux arm64
bloodvessel extract sha256:LAYER_DIGEST /tmp/bv-store /tmp/rootfs
bloodvessel run <image> /bin/sh        # Linux (runc/crun isolation)
bloodvessel ps && bloodvessel doctor
```

---

## Engineering evidence

```mermaid
flowchart LR
    T["27/27<br/>blood test"] --> F["fuzz campaign<br/>90 rounds, clean"]
    F --> S["ASan/UBSan/guard<br/>21/21 clean"]
    S --> D["differential vs<br/>system tar/gzip"]
    D --> C["CI green on 4 targets<br/>x86_64/arm64 × linux/mac/win"]
```

- **Tests:** `blood test` 27/27, `blood lint` 0 findings, fuzz `blood test -k fuzz --fuzz 90` clean, sanitizer runs 21/21 — see [docs/HARDENING.md](docs/HARDENING.md).
- **Differential & smoke:** `ci/smoke.sh`, `ci/differential.sh`, `ci/metrics.sh` — all PASS.
- **CI:** pinned Blood 0.0.26 toolchain, 4 build targets, release artifacts = binary + SHA256 + SBOM.

---

## Honest status

BloodVessel is **not yet a full container runtime**. Known gaps, stated plainly:

- Registry `pull`/`push` is **not implemented** — blocked on a reviewed crypto/TLS backend (Blood's own docs mark its TLS as unaudited, pre-alpha).
- `build` is not implemented; container execution on Linux delegates isolation to runc/crun and has not been exercised on GH runners (rootless userns blocked there) — it needs a userns-enabled host.
- macOS execution requires a Linux VM (not yet integrated).
- No claim of OCI conformance or Docker compatibility.

See the living [STATUS.md](STATUS.md) and the [engineering roadmap](docs/architecture.md).

---

## Links

- 📦 **npm:** https://www.npmjs.com/package/bloodvessel — `npm install -g bloodvessel`
- 📥 **Downloads:** https://www.npmjs.com/package/bloodvessel/v/0.1.0 and release artifacts at https://github.com/z99wE/BloodVessel/releases
- 🐙 **Source:** https://github.com/z99wE/BloodVessel
- 📖 **Docs:** [architecture](docs/architecture.md) · [hardening](docs/HARDENING.md) · [metrics](docs/METRICS.md) · [feasibility](docs/FEASIBILITY.md)
- 🎬 **Trailer:** [assets/trailer.mp4](assets/trailer.mp4)
- 📜 License: [MIT](LICENSE)

---

## Tags

`#container-engine` `#oci` `#oci-image` `#container-runtime` `#blood-lang` `#bloodvessel` `#native` `#static-binary` `#content-addressed-storage` `#sha256` `#digest-verification` `#tar` `#gzip` `#rootfs` `#devops` `#systems-programming` `#compiled-not-interpreted` `#low-latency` `#small-binary` `#supply-chain-security` `#sbom` `#hardening` `#fuzzing` `#open-source`

*Independent of Anomaly, Docker and BloodKit. Blood is pre-alpha; see [STATUS.md](STATUS.md) for release gates.*
