# BloodVessel success metrics

BloodVessel is **not published anywhere yet** — no npm package, no Homebrew tap, no GitHub
release, no public repository. Publishing any of those requires explicit maintainer approval
and is deliberately not automated in this repo. Download counters therefore do not exist yet;
when a release is approved, the real channel counters (GitHub Releases downloads, Homebrew
analytics, npm download counts) become the distribution metrics. No artificial download
traffic, keyword-stuffed listings, or empty integration repos will be created to inflate them.

## Engineering metrics (tracked in-repo, machine-readable)

Measured by `ci/metrics.sh` and committed under `docs/metrics/`; every record carries the
environment (OS, arch, kernel, CPU), timestamp, sample count and raw values.

| Metric | How measured | Baseline (0.1.0, macOS arm64, Apple M5) |
|---|---|---|
| Binary size | `wc -c` of release binary | 369,512 bytes (`docs/metrics/baseline-0.1.0.json`) |
| Cold-start latency | 25 runs of `bloodvessel --version`, wall ms | min 3 / median 3 / max 7 |
| Digest throughput | 256 MiB random file, single stream, digest cross-checked against system sha256 | ~2461 MB/s |
| Unit tests | `blood test` pass/fail counts | 7/7 |
| CLI smoke | `ci/smoke.sh` | PASS |
| `doctor` JSON report | `bloodvessel doctor` | see STATUS.md |

## Release gates (all must pass before 1.0)

1. Unit + integration + CLI smoke + regression tests green on the CI matrix
   (Linux amd64/arm64, macOS arm64, Windows amd64 — actual OSes, not just compilation).
2. OCI conformance checks for image-spec artifacts the tool claims to produce.
3. Crash-recovery and resource-exhaustion tests.
4. Reviewed crypto/TLS backend + independent security review (Blood is pre-alpha and its
   own docs mark its crypto unaudited — explicit blocker).
5. Dependency licence verification + SBOM attached to every release.
6. Benchmarks vs Docker/Podman/containerd under identical workloads, OS, hardware and
   configuration, with raw data published. Partial implementations are never compared against
   complete engines as a "win".

## Distribution metrics (only after an approved release)

- GitHub Releases: download counts per asset (per-OS/arch binary + checksums + SBOM).
- Package channels if approved: Homebrew (`brew install` analytics), npm binary package
  (`npm view bloodvessel downloads`), Linux package manager stats.
- Ecosystem signals: downstream integrations (BloodKit/BloodSugar, CI templates, Dev
  Containers) that contain working examples and tests — counted only when functional.

## Adoption metrics (live sources once published)

- npm downloads: `https://api.npmjs.org/downloads/point/last-month/bloodvessel` and
  per-platform `@bloodvessel/bin-*`; npmjs.com package page stats for `~viktosou`.
- GitHub: `gh api repos/z99wE/BloodVessel --jq '{stars:.stargazers_count, forks:.forks_count, watchers:.subscribers_count}'`;
  release asset download counts via `gh api repos/z99wE/BloodVessel/releases`.
- Homebrew (if/when tap is approved): formula analytics page.
- Health signals beyond counts: issues/PRs opened, CI success rate on main, number of
  downstream projects listing BloodVessel (only counted when functional, never
  self-generated).

## Packaging status (prepared, not published)

- `dist/npm/`: npm package manifest + launcher validated locally (`npm pack --dry-run`,
  launcher tested with a fake platform package: execs the binary and propagates exit codes;
  without a platform package it fails cleanly with exit 1). Platform packages
  `@bloodvessel/bin-<os>-<arch>` are named but NOT published.
- `dist/homebrew/bloodvessel.rb`: formula draft with SHA256 placeholders; NOT submitted.
- `.github/workflows/release.yml`: per-target builds + checksums + SBOM, no publish step.

## How to refresh the numbers

```sh
blood test
bash ci/smoke.sh ./bloodvessel
bash ci/metrics.sh ./bloodvessel docs/metrics/baseline-<version>.json
./bloodvessel doctor
```
