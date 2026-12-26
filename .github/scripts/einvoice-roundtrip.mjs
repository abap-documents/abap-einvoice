#!/usr/bin/env node
/*
 * einvoice-roundtrip - read, written, read again: the same data?
 *
 * For every valid CII instance of the public test instances (npm run
 * instances) the transpiled classes (npm run auto_transpile first) read the
 * file, write it again in the profile its specification identifier names
 * (XRECHNUNG when it names XRechnung, EXTENDED when it names the EXTENDED of
 * ZUGFeRD, EN 16931 otherwise) and read what they
 * wrote. The two invoices are compared field by field; the specification
 * identifier (BT-24) is not compared - the writer writes that of its profile -
 * nor a business process (BT-23) the first file had none of, which the
 * profile XRECHNUNG adds.
 *
 * Valid CII instances: a root CrossIndustryInvoice, in the XRechnung test
 * suite every one; in the ZUGFeRD corpus those under XML-Rechnung/CII and
 * ZUGFeRDv2/correct, without the one named not_validating_*.
 *
 *   node .github/scripts/einvoice-roundtrip.mjs [instances] [report.json]
 *
 * It prints `n of m with the same data` and, per instance that differs, the
 * fields that differ or the error. The report file holds the same as JSON.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const instances = path.resolve(process.argv[2] ?? path.join(ROOT, 'test', 'instances'));
const reportFile = process.argv[3];
const output = path.join(ROOT, 'node', 'output');
if (!fs.existsSync(path.join(output, 'init.mjs'))) {
  console.error('einvoice-roundtrip: run npm run auto_transpile first');
  process.exit(2);
}
if (!fs.existsSync(instances)) {
  console.error('einvoice-roundtrip: run npm run instances first');
  process.exit(2);
}

const init = await import(pathToFileURL(path.join(output, 'init.mjs')).href);
await init.initializeABAP();
const { zabapdoc_cl_adoc_einv_cii: cii } = await import(
  pathToFileURL(path.join(output, 'project', 'zabapdoc_cl_adoc_einv_cii.clas.mjs')).href);

// the valid CII instances
function files(dir) {
  return fs.readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    if (entry.name === '.git') return [];
    const p = path.join(dir, entry.name);
    return entry.isDirectory() ? files(p) : [p];
  });
}
const valid = (file) => {
  const rel = path.relative(instances, file).split(path.sep).join('/');
  if (!rel.endsWith('.xml') || /not_validating/.test(rel)) return false;
  if (!rel.startsWith('xrechnung-testsuite/') && !rel.startsWith('zugferd-corpus/XML-Rechnung/CII/')
      && !rel.startsWith('zugferd-corpus/ZUGFeRDv2/correct/')) return false;
  return /<([A-Za-z0-9_]+:)?CrossIndustryInvoice[\s>]/.test(fs.readFileSync(file, 'utf8').slice(0, 2000));
};
const list = files(instances).filter(valid).sort();

// ABAP data as plain values: initial values left out, so that an empty table
// and a missing one compare the same
function plain(value) {
  if (value instanceof abap.types.Structure) {
    const out = {};
    for (const [key, component] of Object.entries(value.get())) {
      const v = plain(component);
      if (v !== undefined) out[key] = v;
    }
    return Object.keys(out).length ? out : undefined;
  }
  if (value instanceof abap.types.Table) {
    const rows = value.array().map((row) => plain(row) ?? {});
    return rows.length ? rows : undefined;
  }
  const v = value.get();
  if (v === '' || v === 0 || v === '00000000' || (typeof v === 'string' && v.trim() === '')) return undefined;
  return typeof v === 'number' ? String(v) : v;
}
function differences(a, b, at = '') {
  if (JSON.stringify(a) === JSON.stringify(b)) return [];
  if (a && b && typeof a === 'object' && typeof b === 'object') {
    const keys = [...new Set([...Object.keys(a), ...Object.keys(b)])];
    return keys.flatMap((k) => differences(a[k], b[k], Array.isArray(a) ? `${at}[${Number(k) + 1}]` : `${at}-${k}`));
  }
  return [`${at.replace(/^-/, '')}: ${JSON.stringify(a)} -> ${JSON.stringify(b)}`];
}

const xstring = (buffer) => {
  const x = new abap.types.XString();
  x.set(buffer.toString('hex').toUpperCase());
  return x;
};
const str = (value) => {
  const s = new abap.types.String();
  s.set(value);
  return s;
};
// the text of an ABAP exception, else of a JavaScript error
const message = async (e) => {
  if (typeof e?.if_message$get_text === 'function') return (await e.if_message$get_text()).get();
  return e?.message || e?.constructor?.name || String(e);
};

const report = [];
for (const file of list) {
  const rel = path.relative(instances, file).split(path.sep).join('/');
  let first;
  try {
    first = await cii.read({ xml: xstring(fs.readFileSync(file)) });
  } catch (e) {
    report.push({ file: rel, same: false, why: [`read: ${await message(e)}`] });
    continue;
  }
  const one = plain(first) ?? {};
  const profile = /xrechnung/i.test(one.specification_id ?? '') ? 'XRECHNUNG'
    : /:extended$/i.test(one.specification_id ?? '') ? 'EXTENDED' : 'EN 16931';
  let two;
  try {
    const xml = await cii.write({ invoice: first, profile: str(profile) });
    two = plain(await cii.read({ xml })) ?? {};
  } catch (e) {
    report.push({ file: rel, same: false, why: [`write ${profile}: ${await message(e)}`] });
    continue;
  }
  delete one.specification_id;
  delete two.specification_id;
  if (one.business_process === undefined) delete two.business_process;
  const why = differences(one, two);
  report.push({ file: rel, same: why.length === 0, why });
}

const same = report.filter((r) => r.same).length;
for (const r of report.filter((x) => !x.same)) {
  console.log(`differs: ${r.file}`);
  for (const w of r.why) console.log(`  ${w}`);
}
console.log(`einvoice-roundtrip: ${same} of ${report.length} with the same data`);
if (reportFile) fs.writeFileSync(reportFile, `${JSON.stringify({ same, of: report.length, report }, null, 2)}\n`);
