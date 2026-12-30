#!/usr/bin/env node
// Thin zero-Python, zero-native-compile npx wrapper for `@florque/memory`.
// Resolves the precompiled <1.5 MB Blood native `mem` binary from platform `optionalDependencies`,
// seeds `~/.local/share/memory-engine/bin/<version>/mem` (`current` symlink) for zero-Node skill
// launchers (`<skill>/scripts/mem`), and forwards all CLI arguments & stdio transparently.

import { spawnSync } from 'node:child_process';
import crypto from 'node:crypto';
import fs from 'node:fs';
import { createRequire } from 'node:module';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const require = createRequire(import.meta.url);
const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootPkg = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'package.json'), 'utf8'));
const VERSION = rootPkg.version;

const PLATFORM_MAP = {
  darwin: 'darwin',
  linux: 'linux',
  win32: 'windows',
};

const ARCH_MAP = {
  arm64: 'arm64',
  x64: 'x64',
};

function dataRoot() {
  if (process.env.MEMORY_DATA_DIR) return process.env.MEMORY_DATA_DIR;
  if (process.platform === 'win32') {
    const base = process.env.LOCALAPPDATA || path.join(os.homedir(), 'AppData', 'Local');
    return path.join(base, 'memory-engine');
  }
  const xdg = process.env.XDG_DATA_HOME || path.join(os.homedir(), '.local', 'share');
  return path.join(xdg, 'memory-engine');
}

function seedSharedBinaryCache(sourceBin, exeName) {
  try {
    const root = dataRoot();
    const versionDir = path.join(root, 'bin', VERSION);
    const cachedBin = path.join(versionDir, exeName);
    const verifiedPath = `${cachedBin}.verified`;

    if (!fs.existsSync(cachedBin) || !fs.existsSync(verifiedPath)) {
      fs.mkdirSync(versionDir, { recursive: true });
      const tmpPath = path.join(versionDir, `.${exeName}.part.${process.pid}`);
      fs.copyFileSync(sourceBin, tmpPath);
      if (process.platform !== 'win32') {
        fs.chmodSync(tmpPath, 0o755);
      }
      fs.renameSync(tmpPath, cachedBin);

      const bytes = fs.readFileSync(cachedBin);
      const digest = crypto.createHash('sha256').update(bytes).digest('hex');
      fs.writeFileSync(verifiedPath, `${digest} ${bytes.length}\n`, 'utf8');
    }

    if (process.platform !== 'win32') {
      const currentLink = path.join(root, 'bin', 'current');
      const tmpLink = path.join(root, 'bin', `.current.${process.pid}`);
      try { fs.unlinkSync(tmpLink); } catch {}
      fs.symlinkSync(path.join(VERSION, exeName), tmpLink);
      fs.renameSync(tmpLink, currentLink);
    }
    return cachedBin;
  } catch {
    return sourceBin;
  }
}

function resolveBinary() {
  if (process.env.MEMORY_ENGINE_BIN && fs.existsSync(process.env.MEMORY_ENGINE_BIN)) {
    return process.env.MEMORY_ENGINE_BIN;
  }

  const hostOs = PLATFORM_MAP[process.platform];
  const hostArch = ARCH_MAP[process.arch];
  if (!hostOs || !hostArch) {
    console.error(`[florque-memory] Unsupported platform: ${process.platform}/${process.arch}`);
    process.exit(1);
  }

  const exeName = hostOs === 'windows' ? 'mem.exe' : 'mem';
  const pkgName = `@florque/memory-${hostOs}-${hostArch}`;

  try {
    const pkgJsonPath = require.resolve(`${pkgName}/package.json`);
    const pkgDir = path.dirname(pkgJsonPath);
    const candidates = [
      path.join(pkgDir, 'bin', exeName),
      path.join(pkgDir, exeName),
    ];
    for (const candidate of candidates) {
      if (fs.existsSync(candidate)) {
        if (hostOs !== 'windows') {
          try { fs.chmodSync(candidate, 0o755); } catch {}
        }
        return seedSharedBinaryCache(candidate, exeName);
      }
    }
  } catch {
    // Fall back to user-local cached binary installed by `install.sh` or `mem update`.
  }

  const fallbackCurrent = path.join(dataRoot(), 'bin', 'current');
  if (fs.existsSync(fallbackCurrent)) {
    return fallbackCurrent;
  }
  const fallbackVersioned = path.join(dataRoot(), 'bin', VERSION, exeName);
  if (fs.existsSync(fallbackVersioned)) {
    return fallbackVersioned;
  }

  console.error(
    `[florque-memory] Native binary package ${pkgName} was not installed.\n` +
    `Check that npm optionalDependencies are enabled (do not pass --no-optional), or run:\n` +
    `  curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh`
  );
  process.exit(1);
}

const binPath = resolveBinary();
const args = process.argv.slice(2);
const result = spawnSync(binPath, args.length > 0 ? args : ['install'], {
  stdio: 'inherit',
  env: process.env,
});

if (result.error) {
  console.error(`[florque-memory] Failed to execute ${binPath}: ${result.error.message}`);
  process.exit(1);
}
process.exit(result.status ?? 1);
