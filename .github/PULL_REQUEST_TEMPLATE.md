# Pull Request

**Before opening a PR, open an issue first** describing the problem or proposal and wait for a maintainer response. PRs without a linked issue will be closed. Link it below.

## Linked issue
- [ ] This PR is linked to an issue (`Closes #…`) — required

## What and why
- What does this change, and why is it needed?
- Scope: which files/modules does it touch?

## Evidence (required)
- [ ] `blood test` passes locally (paste summary: __/27)
- [ ] `blood lint` clean
- [ ] CI workflow passes on all 4 targets (link the run)
- [ ] For behavior changes: `ci/smoke.sh` and `ci/differential.sh` output attached
- [ ] No new claims without measurement — numbers must come from `ci/metrics.sh` output, not estimates

## Honesty and safety
- [ ] No claim of OCI conformance, Docker compatibility, or benchmark superiority unless backed by a reproducible measurement
- [ ] No new network/TLS code (registry transport is gated on a reviewed crypto backend)
- [ ] No secrets, tokens, or personal data in code, tests, or logs

## AI-use disclosure (required — transparency)
Please declare how AI tools were used in this PR. This is not a ban; undisclosed AI-generated code is.

- [ ] No AI tools used
- [ ] AI-assisted (copilot/autocomplete style) — I have reviewed every line and take responsibility for it
- [ ] AI-generated substantial portions — described here: ___

AI-generated PRs must still pass all checks above and will be reviewed line by line.

## Reviewer checklist
- [ ] Commit messages are plain and descriptive (no tool attribution trailers)
- [ ] Docs/STATUS.md updated if behavior changed
