# Getting BloodVessel onto GitHub Marketplace

GitHub Marketplace does **not** list plain repositories — it lists **GitHub Apps** (and OAuth apps). A repo gets marketplace visibility by shipping an app that uses it. The natural fit here:

**"BloodVessel Verify"** — a GitHub App that runs `bloodvessel store-verify` / `digest` on PR artifacts and posts a verified-check result. Users install it from Marketplace; the repo itself stays the engine.

## Steps (owner actions in the browser — cannot be done by API alone)

1. Create the app from a manifest: https://github.com/settings/apps/new?manifest=… or `POST /app-manifests` with `docs/app-manifest.json` in this repo. You authorize the creation in the browser once.
2. The app subscribes to `pull_request` / `check_run` events, downloads the artifact, runs `bloodvessel digest` + `store-verify`, and reports a check conclusion.
3. In the app's settings → **Marketplace listing** → "List on GitHub Marketplace", fill category (CI/CD, Security), pricing (free), support URL (this repo), and submit for review.
4. GitHub reviews (~a few business days), then the app appears on marketplace.github.com and installs show on the repo's "Used by".

## Alternative (lower effort, also marketplace-visible) — DONE

**`z99wE/bloodvessel-action`** (tag `v1`) is live: a composite GitHub Action wrapping the npm package (`uses: z99wE/bloodvessel-action@v1` with `command: digest|verify|put|store-verify|import-layout|…`). Actions appear in the Marketplace "Actions" category and drive installs of `bloodvessel` itself. See its README for workflow examples.

## SEO already applied to the repo

- Keyword-rich "About" description (Docker/OCI alternative, CI artifact trust, supply-chain, sha256, static binary) + homepage → npm package
- 20 topics: container-engine, oci, oci-image, container-runtime, docker-alternative, ci-cd, supply-chain-security, content-addressable-storage, image-verification, blood-lang, systems-programming, static-binary, sha256, devops, compiler, systems, linux, macos, windows, open-source
- README tags/hashtag block + Mermaid diagrams + trailer for dwell time
