#!/usr/bin/env node
// bloodvessel npm launcher: locates the platform binary from the matching
// @bloodvessel/bin-<platform>-<arch> optional dependency and execs it.
// PREPARED BUT NOT PUBLISHED — publishing requires explicit maintainer approval.
"use strict";
const { spawnSync } = require("child_process");
const path = require("path");
const fs = require("fs");

const platformMap = {
  linux: "linux",
  darwin: "darwin",
  win32: "win",
};
const archMap = {
  x64: "x64",
  arm64: "arm64",
};

function findBinary() {
  const plat = platformMap[process.platform];
  const arch = archMap[process.arch];
  if (!plat || !arch) return null;
  const pkg = `@bloodvessel/bin-${plat}-${arch}`;
  const exe = process.platform === "win32" ? "bloodvessel.exe" : "bloodvessel";
  try {
    const dir = path.dirname(require.resolve(`${pkg}/package.json`));
    const candidate = path.join(dir, "bin", exe);
    if (fs.existsSync(candidate)) return candidate;
  } catch (_) {
    // optional dependency not installed for this platform
  }
  return null;
}

const bin = findBinary();
if (!bin) {
  console.error(
    "bloodvessel: no prebuilt binary for this platform (" +
      process.platform + "/" + process.arch + "). " +
      "Build from source: https://github.com/bloodvessel/bloodvessel"
  );
  process.exit(1);
}
const r = spawnSync(bin, process.argv.slice(2), { stdio: "inherit" });
if (r.error) {
  console.error("bloodvessel: failed to start binary: " + r.error.message);
  process.exit(1);
}
process.exit(r.status === null ? 1 : r.status);
