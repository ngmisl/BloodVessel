# Feasibility findings (verified against Blood 0.0.25, macOS arm64)

## Verified Blood capabilities used by BloodVessel

- `std.sys.Fs`: open with `OpenHow` variants (incl. `ReadNonBlockNoFollow`,
  `ReadWriteCreateNew`), `read_some_max`, `write_all`, `stat_fd`, `sync` (`std.os.SyncMode`),
  `rename`, `make_dir_all`, `exists`, `list`, `remove`, `read`/`write` whole-file helpers.
  All exercised by unit tests under `std.sys.MemFs` and by the CLI smoke test on the real FS.
- `std.crypto.Sha256` + `std.enc.hex_32`: streaming SHA-256, validated against published
  vectors (`abc`, empty input) and against `sha256sum`/`shasum` in CI.
- `std.json`: streaming `Cursor` API (`field`, `get_field`, `as_str`, `as_u64`,
  `next_elem`, `kind`) used for OCI manifest/index parsing without building a DOM.
- `std.path.join_in(std.path.host_flavor(), ..)`: host-flavored path joins for
  cross-platform path construction.
- `std.sys.MemFs` test layer supports open/read/write/stat/rename/mkdir/list/remove/sync,
  enabling hermetic store/layout tests.
- `std.compress.deflate` provides raw/zlib inflate (used to build an RFC 1952 gzip decoder
  with CRC32 via `std.hash.crc32`); `std.num.parse_u64_radix` parses tar octal fields;
  `std.enc.base64_decode_vec` decodes fixtures. No std tar/gzip module exists, so both are
  implemented in-repo on top of these primitives and tested against system tar/gzip output.
- Language notes learned this iteration: `let` (not `var`), `?` propagation required for
  fallible calls, leading-dot enum constructors need expected types (use `std.Option.Some(..)`
  / `std.Option.None<T>` where ambiguous), `str` slicing `s[7..]` borrows (`.clone()` to own).

## Unsupported / caution areas

- Blood 0.0.25 is pre-alpha; per its own documentation the crypto and TLS implementation is
  unaudited and not for production use. Registry transport (Phase 2) is blocked on a
  reviewed crypto/TLS backend — recorded as a release gate, not worked around.
- Windows support is evaluated later; current native testing is macOS arm64 only.
  Path handling uses `std.path.host_flavor()` so the portable core does not hardcode POSIX.

## Decisions

- Daemonless, portable-core/OS-backend split: all current code is portable Blood; no native
  FFI shims are needed for the image core so far.
- Container execution will use established audited runtime components (runc/crun) via the
  OCI runtime spec until Blood-native isolation is independently validated; no unverified
  isolation will be described as secure.
- No Docker/Podman subprocess is invoked anywhere; the binary is self-contained.
