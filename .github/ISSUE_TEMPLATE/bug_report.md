---
name: Bug report
about: Something is broken or behaves unsafely
title: "bug: "
labels: bug
---

**Please search existing issues first** — duplicates will be closed.

## What happened
Describe the behavior you saw.

## What you expected
Describe the correct behavior.

## Reproduction (required)
- OS/arch and Blood compiler version (`bloodvessel --version`, `blood --version`)
- Exact commands and input files
- Actual output (paste, do not paraphrase)

## Evidence
- [ ] Output of `bloodvessel doctor`
- [ ] Relevant logs / `ci/smoke.sh` output if applicable
- [ ] Security-relevant? say so in the first line (e.g. path traversal, digest mismatch) — do NOT post exploit details publicly beyond what is needed to reproduce; mention if you prefer coordinated disclosure

## AI-use disclosure
- [ ] No AI tools used to produce this report
- [ ] AI-assisted — I have verified the reproduction steps myself
