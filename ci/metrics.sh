#!/usr/bin/env bash
# Measures BloodVessel engineering metrics and writes a machine-readable JSON record.
# Usage: ci/metrics.sh ./bloodvessel [out.json]
# All numbers are measured on this machine, this run; no extrapolation.
set -euo pipefail
BIN="${1:-./bloodvessel}"
OUT="${2:-docs/metrics/baseline.json}"
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT

SIZE=$(wc -c < "$BIN" | tr -d ' ')

# Cold-start latency: N runs of a trivial command, wall-clock milliseconds.
SAMPLES=25
STARTS=""
for _ in $(seq "$SAMPLES"); do
  S=$(date +%s%N)
  "$BIN" --version >/dev/null
  E=$(date +%s%N)
  STARTS="$STARTS $(( (E - S) / 1000000 ))"
done
STARTS=$(echo $STARTS | tr ' ' '\n' | sort -n)
MIN=$(echo "$STARTS" | head -1)
MED=$(echo "$STARTS" | sed -n "$((SAMPLES / 2 + 1))p")
MAX=$(echo "$STARTS" | tail -1)

# Digest throughput on a 256 MiB random blob.
dd if=/dev/urandom of="$W/big" bs=1048576 count=256 2>/dev/null
S=$(date +%s%N)
HEX=$("$BIN" digest "$W/big" | awk '{print $1}' | sed 's/sha256://')
E=$(date +%s%N)
MS=$(( (E - S) / 1000000 ))
[ "$MS" -lt 1 ] && MS=1
MBPS=$(( 256000 / MS ))
# cross-check against the system hasher
if command -v sha256sum >/dev/null; then REF=$(sha256sum "$W/big" | awk '{print $1}'); else REF=$(shasum -a 256 "$W/big" | awk '{print $1}'); fi
[ "$HEX" = "$REF" ] || { echo "digest mismatch against system hasher" >&2; exit 1; }

mkdir -p "$(dirname "$OUT")"
cat > "$OUT" <<EOF
{
  "tool": "bloodvessel",
  "version": "$("$BIN" --version | awk '{print $2}')",
  "measured_at_utc": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "environment": {
    "os": "$(uname -s)",
    "arch": "$(uname -m)",
    "kernel": "$(uname -r)",
    "cpu": "$(sysctl -n machdep.cpu.brand_string 2>/dev/null || grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2 | xargs || echo unknown)"
  },
  "metrics": {
    "binary_size_bytes": $SIZE,
    "cold_start_ms": { "samples": $SAMPLES, "min": $MIN, "median": $MED, "max": $MAX },
    "digest_throughput": { "workload": "256 MiB random file, single stream", "wall_ms": $MS, "approx_mb_s": $MBPS, "digest_verified_against_system_hasher": true }
  }
}
EOF
echo "wrote $OUT"
