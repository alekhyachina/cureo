#!/usr/bin/env node
/**
 * One-command local startup for the whole Cureo stack.
 *
 *   npm run dev        (from the repo root)
 *
 * Starts, in dependency order:
 *   1. MongoDB      - only if nothing is already listening on 27017
 *   2. API          - server/  (needs Mongo up first, because connectDB()
 *                     swallows its own connection error and the process would
 *                     otherwise serve traffic with no database)
 *   3. Worker       - server/  (predictions silently queue forever without it)
 *   4. Web          - web/     (Vite dev server)
 *
 * Redis is NOT started here: Memurai is installed as an automatic Windows
 * service, so it is already running. If it is not, this script says so rather
 * than failing obscurely later - starting a service needs elevation.
 *
 * Re-running is safe. Anything already listening on its port is left alone.
 */

const { spawn } = require('child_process');
const net = require('net');
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..');

// Override with CUREO_MONGOD if your mongod lives somewhere else.
const MONGOD_CANDIDATES = [
  process.env.CUREO_MONGOD,
  'D:\\mongodb\\bin\\mongod.exe',
  'C:\\Program Files\\MongoDB\\Server\\8.0\\bin\\mongod.exe',
  'C:\\Program Files\\MongoDB\\Server\\7.0\\bin\\mongod.exe',
].filter(Boolean);

const MONGO_DBPATH = process.env.CUREO_MONGO_DBPATH || 'D:\\mongodb\\data';
const MONGO_LOGPATH = process.env.CUREO_MONGO_LOGPATH || 'D:\\mongodb\\logs\\mongod.log';

const COLORS = {
  mongo: '\x1b[90m',
  api: '\x1b[36m',
  worker: '\x1b[35m',
  web: '\x1b[32m',
  sys: '\x1b[33m',
};
const RESET = '\x1b[0m';

const children = [];
let shuttingDown = false;

function log(tag, line) {
  const colour = COLORS[tag] || '';
  process.stdout.write(`${colour}[${tag.padEnd(6)}]${RESET} ${line}\n`);
}

function connects(port, host, timeout) {
  return new Promise((resolve) => {
    const socket = new net.Socket();
    const finish = (open) => {
      socket.destroy();
      resolve(open);
    };
    socket.setTimeout(timeout);
    socket.once('connect', () => finish(true));
    socket.once('timeout', () => finish(false));
    socket.once('error', () => finish(false));
    socket.connect(port, host);
  });
}

// Both address families must be probed. Vite binds to `localhost`, which on
// Windows resolves to IPv6 — it listens on [::1] ONLY, so a 127.0.0.1 probe
// gets ECONNREFUSED and the service looks down when it is fine. mongod and the
// API bind IPv4, so checking either family alone gives a false negative for
// one service or the other.
async function portOpen(port, timeout = 700) {
  const [v4, v6] = await Promise.all([
    connects(port, '127.0.0.1', timeout),
    connects(port, '::1', timeout),
  ]);
  return v4 || v6;
}

async function waitForPort(port, tag, timeoutMs = 40000) {
  const deadline = Date.now() + timeoutMs;
  while (Date.now() < deadline) {
    if (await portOpen(port)) return true;
    await new Promise((r) => setTimeout(r, 400));
  }
  log('sys', `timed out waiting for ${tag} on port ${port}`);
  return false;
}

function register(tag, child) {
  children.push({ tag, child });

  const pipe = (stream) => {
    let buffer = '';
    stream.on('data', (chunk) => {
      buffer += chunk.toString();
      const lines = buffer.split(/\r?\n/);
      buffer = lines.pop();
      lines.filter((l) => l.trim()).forEach((l) => log(tag, l));
    });
  };
  pipe(child.stdout);
  pipe(child.stderr);

  child.on('exit', (code) => {
    if (!shuttingDown) log('sys', `${tag} exited with code ${code}`);
  });

  return child;
}

// A real executable: spawn it directly, no shell. Arguments are passed as
// discrete argv entries, so paths containing spaces need no quoting.
function startExe(tag, exe, args, cwd) {
  return register(tag, spawn(exe, args, { cwd, windowsHide: true }));
}

// npm scripts. On Windows `npm` is a .cmd shim, and since the fix for
// CVE-2024-27980 Node refuses to spawn .cmd/.bat directly — it throws
// `spawn EINVAL` — so shell:true is required here. Passing the whole command
// as ONE string with no args array is what keeps Node's DEP0190 warning about
// unescaped arguments quiet; that warning only fires for shell + args.
function startNpm(tag, script, cwd) {
  return register(tag, spawn(`npm ${script}`, { cwd, shell: true, windowsHide: true }));
}

function shutdown() {
  if (shuttingDown) return;
  shuttingDown = true;
  log('sys', 'shutting down…');
  for (const { child } of children) {
    try {
      // Windows child processes spawned through a shell need the tree killed,
      // otherwise node/mongod survive the parent exiting.
      if (process.platform === 'win32') {
        spawn('taskkill', ['/pid', String(child.pid), '/T', '/F'], {
          stdio: 'ignore',
        });
      } else {
        child.kill('SIGINT');
      }
    } catch {
      /* already gone */
    }
  }
  setTimeout(() => process.exit(0), 900);
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);

async function main() {
  log('sys', 'starting Cureo local stack');

  // --- Redis (Memurai). Not started here; report clearly if absent. ---
  if (await portOpen(6379)) {
    log('sys', 'redis  : already running on 6379 (Memurai service)');
  } else {
    log('sys', 'redis  : NOT running on 6379.');
    log('sys', '         Predictions will queue forever without it.');
    log('sys', '         Start it with:  Start-Service Memurai   (needs admin)');
  }

  // --- MongoDB ---
  if (await portOpen(27017)) {
    log('sys', 'mongo  : already running on 27017, leaving it alone');
  } else {
    const mongod = MONGOD_CANDIDATES.find((p) => fs.existsSync(p));
    if (!mongod) {
      log('sys', 'mongo  : mongod.exe not found. Looked in:');
      MONGOD_CANDIDATES.forEach((p) => log('sys', `           ${p}`));
      log('sys', '         Set CUREO_MONGOD to its full path and re-run.');
      process.exit(1);
    }
    log('sys', `mongo  : starting ${mongod}`);
    // No shell, so paths with spaces need no quoting — they are passed as
    // discrete argv entries.
    startExe('mongo', mongod, [
      '--dbpath', MONGO_DBPATH,
      '--logpath', MONGO_LOGPATH,
      '--port', '27017',
      '--bind_ip', '127.0.0.1',
    ], ROOT);

    if (!(await waitForPort(27017, 'mongodb'))) {
      log('sys', `check the log at ${MONGO_LOGPATH}`);
      shutdown();
      return;
    }
    log('sys', 'mongo  : ready');
  }

  // --- API (only after Mongo is confirmed up) ---
  if (await portOpen(8000)) {
    log('sys', 'api    : something is already listening on 8000, skipping');
  } else {
    startNpm('api', 'start', path.join(ROOT, 'server'));
    await waitForPort(8000, 'api');
  }

  // --- Worker (no port of its own, so it is always started) ---
  startNpm('worker', 'run worker', path.join(ROOT, 'server'));

  // --- Web ---
  if (await portOpen(5173)) {
    log('sys', 'web    : something is already listening on 5173, skipping');
  } else {
    startNpm('web', 'run dev', path.join(ROOT, 'web'));
    await waitForPort(5173, 'web');
  }

  log('sys', '');
  log('sys', 'Cureo is up  ->  http://localhost:5173');
  log('sys', 'press Ctrl+C to stop everything');
}

main().catch((err) => {
  log('sys', `startup failed: ${err.message}`);
  shutdown();
});
