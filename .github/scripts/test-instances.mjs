#!/usr/bin/env node
/*
 * test-instances - the public test instances, at pinned versions, into a
 * folder git ignores. They are not committed: they are the work of others
 * and large; later tasks (the round trip, the measure) read them from there.
 *
 *   XRechnung test suite   KoSIT, Apache 2.0
 *                          the valid business and technical cases of XRechnung,
 *                          in CII and UBL
 *   ZUGFeRD corpus         ZUGFeRD community, Apache 2.0
 *                          ZUGFeRD, Factur-X and XRechnung files of many
 *                          producers, valid ones and ones with known errors
 *
 *   node .github/scripts/test-instances.mjs [folder]     (default test/instances)
 *
 * Each source is fetched by its commit - a git commit id pins the content as a
 * checksum does - into <folder>/<name>. A folder that already holds the commit
 * is left as it is. To move a version, change `commit` below (and `tag` where
 * there is one) and say so in the change.
 */
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const folder = path.resolve(process.argv[2] ?? path.join(ROOT, 'test', 'instances'));

const SOURCES = [
  {
    name: 'xrechnung-testsuite',
    url: 'https://github.com/itplr-kosit/xrechnung-testsuite',
    tag: 'v2026-08-31',
    commit: '44c3905c69ca236aa3b94c04be1b7e9bd066ba03',
  },
  {
    name: 'zugferd-corpus',
    url: 'https://github.com/ZUGFeRD/corpus',
    tag: '',
    commit: '031269e9c4f15dc1ce79da7e4b3f7dd5d294f059',
  },
];

const git = (cwd, ...args) => execFileSync('git', args, { cwd, encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit'] }).trim();

function count(dir, ext) {
  let n = 0;
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === '.git') continue;
    const p = path.join(dir, entry.name);
    if (entry.isDirectory()) n += count(p, ext);
    else if (entry.name.toLowerCase().endsWith(ext)) n += 1;
  }
  return n;
}

fs.mkdirSync(folder, { recursive: true });
for (const source of SOURCES) {
  const dir = path.join(folder, source.name);
  let current = '';
  try {
    current = git(dir, 'rev-parse', 'HEAD');
  } catch {
    current = '';
  }
  if (current !== source.commit) {
    fs.rmSync(dir, { recursive: true, force: true });
    fs.mkdirSync(dir, { recursive: true });
    git(dir, 'init', '-q');
    git(dir, 'remote', 'add', 'origin', source.url);
    git(dir, 'fetch', '-q', '--depth', '1', 'origin', source.commit);
    git(dir, 'checkout', '-q', '--detach', 'FETCH_HEAD');
    current = git(dir, 'rev-parse', 'HEAD');
    if (current !== source.commit) {
      console.error(`test-instances: ${source.name} is at ${current}, not at ${source.commit}`);
      process.exit(1);
    }
  }
  const version = source.tag ? `${source.tag} (${source.commit.slice(0, 12)})` : source.commit.slice(0, 12);
  console.log(`test-instances: ${source.name} ${version} - ${count(dir, '.xml')} XML, ${count(dir, '.pdf')} PDF files`);
}
console.log(`test-instances: in ${folder}`);
