#!/usr/bin/env node
// bloodvessel npm launcher: picks the prebuilt binary for this platform from
// vendor/<platform>-<arch>/ and execs it, propagating the exit code.
"use strict";
const { spawnSync } = require("child_process");
const path = require("path");
const fs = require("fs");

const platformMap = { linux: "linux", darwin: "darwin", win32: "win" };
const archMap = { x64: "x64", arm64: "arm64" };

function findBinary() {
  const plat = platformMap[process.platform];
  const arch = archMap[process.arch];
  if (!plat || !arch) return null;
  const exe = process.platform === "win32" ? "bloodvessel.exe" : "bloodvessel";
  const candidate = path.join(__dirname, "..", "vendor", `${plat}-${arch}`, exe);
  return fs.existsSync(candidate) ? candidate : null;
}

const bin = findBinary();
if (!bin) {
  console.error(
    "bloodvessel: no prebuilt binary for " + process.platform + "/" + process.arch +
    " (have linux-x64, linux-arm64, darwin-arm64, win-x64). Build from source: https://github.com/z99wE/BloodVessel"
  );
  process.exit(1);
}
const r = spawnSync(bin, process.argv.slice(2), { stdio: "inherit" });
if (r.error) {
  console.error("bloodvessel: failed to start binary: " + r.error.message);
  process.exit(1);
}
process.exit(r.status === null ? 1 : r.status);
