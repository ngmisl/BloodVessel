# Distribution (prepared, not published)

Nothing here is published. Publishing any channel requires explicit maintainer approval;
this directory only contains validated, ready-to-use packaging so approval is one step.

## Channels prepared

| Channel | Path | Status |
|---|---|---|
| npm (single package, all binaries vendored) | `dist/npm/` | `bloodvessel` package with `vendor/<plat>-<arch>/` binaries + launcher; validated by pack→extract→run; NOT yet published (needs OTP on ~viktosou, 2FA auth-only). The `@bloodvessel` scope does not exist, so scoped platform packages were replaced by the single vendored package |
| Homebrew | `dist/homebrew/bloodvessel.rb` | formula draft; SHA256 placeholders filled at release time; NOT submitted to any tap |
| GitHub Releases | `.github/workflows/release.yml` | build+checksum+SBOM workflow, no publish step enabled |
| Linux package managers (deb/rpm) | — | evaluated after first approved release |

## How npm distribution works

`bloodvessel` is a single package: a thin Node launcher (`bin/bloodvessel.js`) plus the
Blood-compiled binaries under `vendor/<platform>-<arch>/` (built by `release.yml` per
OS/arch, each with a CHECKSUM.txt and SBOM.json from the release artifacts). The launcher
picks the matching binary and execs it, propagating the exit code. Validated locally:
`npm pack` → extract tarball → `node bin/bloodvessel.js --version` runs the real binary.

## Download metrics

Download counters only exist after a real release: GitHub Releases asset counts, npm
`npm view bloodvessel downloads`, Homebrew analytics. No artificial traffic, placeholder
listings, or empty repos are created to inflate them. See `docs/METRICS.md`.
