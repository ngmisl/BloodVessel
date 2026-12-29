# Engineering roadmap and release gates

## Architecture
- CLI: strict argument parsing, explicit errors, stable machine-readable outputs to be added.
- Image core: OCI descriptor/schema validation, streaming digest and size checks, content-addressed immutable blob storage with atomic publish.
- Image transport: authenticated registry client, bounded downloads, verified manifests and resumable transfers.
- Snapshotter: layer application, whiteouts, path safety, ownership mappings and crash recovery. Implemented so far: verified single-layer extraction (tar and tar+gzip) with path-traversal rejection and whiteouts; multi-layer stacking is next.
- Linux runtime: OCI-compatible bundle execution. Implemented: verified multi-layer rootfs assembly (diff_id chain checked), OCI runtime config.json generation, one-shot `run` delegating isolation to runc/crun with exit-code propagation. Next: persistent container state (ps/stop/rm/logs), rootless mode, cgroups resource limits.
- Build engine: deterministic cache keys, dependency scheduling and reproducible images.
- Network: explicit policy, rootless support and lifecycle cleanup.
- macOS: a separately managed Linux VM, not native Linux containers.

## Quality gates
1. Unit tests, native CLI smoke tests and differential digest checks on both Linux architectures and macOS.
2. Reviewed crypto/TLS implementation, fuzzing of parsers, independent security review.
3. OCI conformance and isolation tests before any container execution release.
4. Recovery tests across disk failures, interruption and resource exhaustion.
5. Measure startup latency, idle RSS, throughput and binary size against equivalent workloads. Report OS, hardware, versions, sample count and distributions; no extrapolation from the initial executable size.

The first milestone is a correctness-first image core. Production readiness is not established by compilation alone.
