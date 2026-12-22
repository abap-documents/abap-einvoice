#!/usr/bin/env node
/*
 * einvoice-measure - the verdict of the ABAP classes against that of the
 * reference validator, over the public test instances.
 *
 *   node .github/scripts/einvoice-measure.mjs prepare <instances> <folder>
 *     copies every XML instance of the XRechnung test suite and the ZUGFeRD
 *     corpus (npm run instances) whose root is CrossIndustryInvoice, Invoice
 *     or CreditNote into one folder, the path in its name - the KoSIT
 *     validator names its reports after the file. Files above 2 MB are left
 *     out: under the transpiler they take minutes.
 *
 *   node .github/scripts/einvoice-measure.mjs compare <folder> <reports> [differences.json]
 *     reads the reports of the KoSIT validator (configuration of XRechnung)
 *     for the files of <folder>, validates every file with the transpiled
 *     classes (npm run auto_transpile first) - zabapdoc_cl_adoc_einv=>validate( )
 *     in the profile the validator chose: XRECHNUNG for its XRechnung
 *     scenarios, EN 16931 for its EN 16931 scenarios - and compares:
 *       - the verdict: valid (no error) or not; the validator's acceptance
 *       - the rules: the codes of its errors against the rules of the errors
 *         of the classes.
 *     A file no scenario of the validator takes (another profile of ZUGFeRD)
 *     is not measured. Prints `n of m with the same verdict`, writes every
 *     difference into differences.json, and exits 1 when the count or proportion falls below the
 *     baseline recorded in .github/einvoice-measure.json.
 */
import {meetsBaseline} from './agreement.mjs';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const RECORD = path.join(ROOT, '.github', 'einvoice-measure.json');
const [action, ...args] = process.argv.slice(2);

function files(dir) {
  return fs.readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    if (entry.name === '.git') return [];
    const p = path.join(dir, entry.name);
    return entry.isDirectory() ? files(p) : [p];
  });
}

if (action === 'prepare') {
  const [instances, folder] = args.map((a) => path.resolve(a));
  fs.mkdirSync(folder, { recursive: true });
  let n = 0;
  for (const file of files(instances).sort()) {
    if (!file.toLowerCase().endsWith('.xml') || fs.statSync(file).size > 2 * 1024 * 1024) continue;
    const head = fs.readFileSync(file, 'utf8').slice(0, 3000);
    if (!/<([A-Za-z0-9_]+:)?(CrossIndustryInvoice|Invoice|CreditNote)[\s>]/.test(head)) continue;
    const name = path.relative(instances, file).split(path.sep).join('__');
    fs.copyFileSync(file, path.join(folder, name));
    n += 1;
  }
  console.log(`einvoice-measure: ${n} instances in ${folder}`);
  process.exit(0);
}

if (action !== 'compare') {
  console.error('usage: einvoice-measure.mjs prepare <instances> <folder> | compare <folder> <reports> [differences.json]');
  process.exit(2);
}

const [folder, reports, differencesFile] = args.map((a) => path.resolve(a));
const output = path.join(ROOT, 'node', 'output');
const init = await import(pathToFileURL(path.join(output, 'init.mjs')).href);
await init.initializeABAP();
const { zabapdoc_cl_adoc_einv: einv } = await import(
  pathToFileURL(path.join(output, 'project', 'zabapdoc_cl_adoc_einv.clas.mjs')).href);

const str = (value) => {
  const s = new abap.types.String();
  s.set(value);
  return s;
};
const xstring = (buffer) => {
  const x = new abap.types.XString();
  x.set(buffer.toString('hex').toUpperCase());
  return x;
};
const message = async (e) => {
  if (typeof e?.if_message$get_text === 'function') return (await e.if_message$get_text()).get();
  return e?.message || String(e);
};

const result = [];
for (const file of fs.readdirSync(folder).filter((f) => f.endsWith('.xml')).sort()) {
  const report = path.join(reports, `${file.slice(0, -4)}-report.xml`);
  if (!fs.existsSync(report)) continue;
  const text = fs.readFileSync(report, 'utf8');
  if (!/<rep:scenarioMatched>/.test(text)) continue;
  const scenario = /<rep:scenarioMatched>[\s\S]*?<s:name>([^<]*)<\/s:name>/.exec(text)?.[1] ?? '';
  const profile = /XRechnung/.test(scenario) ? 'XRECHNUNG' : 'EN 16931';
  if (/Extension|CVD/.test(scenario)) continue;
  const accepted = /<rep:accept\s*\/?>|<rep:accept>/.test(text);
  const theirs = [...new Set([...text.matchAll(/<rep:message\b[^>]*\blevel="error"[^>]*\bcode="([^"]+)"/g)].map((m) => m[1]))].sort();
  const schemaInvalid = /<rep:validationStepResult[^>]*id="val-xsd"[^>]*valid="false"/.test(text);

  let ours = [];
  let error = '';
  try {
    const findings = await einv.validate({ xml: xstring(fs.readFileSync(path.join(folder, file))), profile: str(profile) });
    ours = [...new Set(findings.array().map((r) => r.get()).filter((f) => f.severity.get() === 'ERROR').map((f) => f.rule.get()))].sort();
  } catch (e) {
    error = await message(e);
  }
  const valid = !error && ours.length === 0;
  result.push({
    file,
    profile,
    same: valid === accepted,
    reference: accepted ? 'valid' : 'invalid',
    abap: error ? `error: ${error}` : valid ? 'valid' : 'invalid',
    schema_invalid: schemaInvalid,
    only_reference: theirs.filter((r) => !ours.includes(r)),
    only_abap: ours.filter((r) => !theirs.includes(r)),
  });
}

const same = result.filter((r) => r.same).length;
const record = JSON.parse(fs.readFileSync(RECORD, 'utf8'));
console.log(`einvoice-measure: ${same} of ${result.length} with the same verdict (recorded: ${record.same} of ${record.of ?? '?'})`);
for (const r of result.filter((x) => !x.same)) {
  console.log(`differs: ${r.file} (${r.profile}) - reference ${r.reference}, abap ${r.abap}`);
  if (r.only_reference.length) console.log(`  only the reference: ${r.only_reference.join(' ')}`);
  if (r.only_abap.length) console.log(`  only abap: ${r.only_abap.join(' ')}`);
}
const falseAccepts = result.filter(r => !r.same && r.abap === 'valid').length;
const falseRejects = result.filter(r => !r.same && r.abap !== 'valid').length;
console.log(`False accepts: ${falseAccepts}, false rejects: ${falseRejects}`);
if (differencesFile) {
  fs.writeFileSync(differencesFile, `${JSON.stringify({ same, of: result.length, falseAccepts, falseRejects, result: result.filter((r) => !r.same || r.only_reference.length || r.only_abap.length) }, null, 2)}\n`);
}
if (!meetsBaseline(same, result.length, record)) {
  console.error(`einvoice-measure: ${same}/${result.length} failed the count or proportion baseline of ${record.same}/${record.of}`);
  process.exit(1);
}
