# bloodvessel orb (CircleCI Orb Registry)

Community orb wrapping [BloodVessel](https://github.com/z99wE/BloodVessel) — verify
OCI image layers/artifacts by canonical SHA-256 digest + size. MIT. npm: bloodvessel.

## Usage
```yaml
orbs:
  bloodvessel: z99wE/bloodvessel@1.0.0
workflows:
  verify:
    jobs:
      - bloodvessel/verify:
          path: dist/layer.tar.gz
          digest: sha256:…
          size: 268435456
```

## Publishing (owner action, one-time)
`circleci orb publish promote z99wE/bloodvessel@1.0.0 major` after `circleci orb pack src` + `circleci orb publish src/@orb.yml z99wE/bloodvessel@1.0.0` — requires CircleCI login (not available to the agent).
