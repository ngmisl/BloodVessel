# Distribution (prepared, not published)

Nothing here is published. Publishing any channel requires explicit maintainer approval;
this directory only contains validated, ready-to-use packaging so approval is one step.

## Channels prepared

| Channel | Path | Status |
|---|---|---|
| npm (with per-platform binary packages) | `dist/npm/` | manifest + launcher validated locally with `npm pack --dry-run`; platform packages `@bloodvessel/bin-*` are named but NOT published |
| Homebrew | `dist/homebrew/bloodvessel.rb` | formula draft; SHA256 placeholders filled at release time; NOT submitted to any tap |
| GitHub Releases | `.github/workflows/release.yml` | build+checksum+SBOM workflow, no publish step enabled |
| Linux package managers (deb/rpm) | — | evaluated after first approved release |

## How npm distribution would work

`bloodvessel` (this package) is a thin Node launcher (`bin/bloodvessel.js`) that resolves
the matching `@bloodvessel/bin-<platform>-<arch>` optional dependency and execs its binary,
propagating the exit code. The real binary is the Blood-compiled executable built by
`release.yml` per OS/arch with SHA-256 checksums and an SBOM.

## Download metrics

Download counters only exist after a real release: GitHub Releases asset counts, npm
`npm view bloodvessel downloads`, Homebrew analytics. No artificial traffic, placeholder
listings, or empty repos are created to inflate them. See `docs/METRICS.md`.
