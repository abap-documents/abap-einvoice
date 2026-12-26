#!/usr/bin/env node
/*
 * einvoice-validate - the XML files the classes write, for the reference
 * validators.
 *
 * The unit tests compare the XML with expected files; whether an e-invoice
 * is valid only the validators of the standard can say. This script writes
 * the sample invoices with the transpiled classes (run `npm run
 * auto_transpile` first) into a folder, one file per sample and syntax - in
 * CII as <name>.xml, in UBL as <name>.ubl.xml:
 *
 *   minimal.xml, allowances-charges.xml, vat-rates.xml
 *                          the invoices of the unit tests (test/cii/)
 *   en16931-invoice.xml, en16931-credit-note.xml, xrechnung-credit-note.xml
 *                          one more per profile and document type
 *   xrechnung-corrected.xml, en16931-self-billed.xml
 *                          the document types 384 and 389
 *   xrechnung-calculated.xml
 *                          an invoice whose amounts calculate( ) filled
 *   xrechnung-not-subject.xml
 *                          an invoice not subject to VAT (category O)
 *   demo.xml               the invoice of zabapdoc_cl_adoc_einv_demo=>invoice( )
 *
 * The samples are those of ltcl_samples=>samples( ), the local test class of
 * zabapdoc_cl_adoc_einv_cii - one place for the unit tests and for this
 * script. Beside the files it writes samples.json: the name, the profile and
 * the syntax of each file, for the workflow.
 *
 * The samples of the profiles of ZUGFeRD (ltcl_samples=>zugferd( )) are CII
 * only and go into the subfolder zugferd/, as <name>.xml: the KoSIT validator
 * has no scenario for them, Mustang validates them. The script fails when a
 * profile of zabapdoc_cl_adoc_einv=>profiles has no file.
 *
 *   node .github/scripts/einvoice-validate.mjs <folder>
 *
 * The workflow einvoice_validate.yaml hands the files to the KoSIT validator
 * with the configuration of XRechnung and to Mustang.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const folder = process.argv[2];
if (!folder) {
  console.error('usage: node .github/scripts/einvoice-validate.mjs <folder>');
  process.exit(2);
}
const output = path.join(ROOT, 'node', 'output');
if (!fs.existsSync(path.join(output, 'init.mjs'))) {
  console.error('einvoice-validate: run npm run auto_transpile first');
  process.exit(2);
}

const init = await import(pathToFileURL(path.join(output, 'init.mjs')).href);
await init.initializeABAP();
const module = async (file) => import(pathToFileURL(path.join(output, 'project', file)).href);
const { zabapdoc_cl_adoc_einv: einv } = await module('zabapdoc_cl_adoc_einv.clas.mjs');
const { ltcl_samples: samples } = await module('zabapdoc_cl_adoc_einv_cii.clas.testclasses.mjs');

const str = (value) => {
  const result = new abap.types.String();
  result.set(value);
  return result;
};

fs.mkdirSync(folder, { recursive: true });
const list = [];
for (const row of (await samples.samples()).array()) {
  const sample = row.get();
  const name = sample.name.get();
  const profile = sample.profile.get();
  for (const [syntax, file] of [['CII', `${name}.xml`], ['UBL', `${name}.ubl.xml`]]) {
    const xml = await einv.write({ invoice: sample.invoice, syntax: str(syntax), profile: sample.profile });
    fs.writeFileSync(path.join(folder, file), Buffer.from(xml.get(), 'hex'));
    list.push({ file, profile, syntax });
    console.log(`einvoice-validate: ${file} (${syntax}, ${profile})`);
  }
}
const zugferd = path.join(folder, 'zugferd');
fs.mkdirSync(zugferd, { recursive: true });
for (const row of (await samples.zugferd()).array()) {
  const sample = row.get();
  const file = `zugferd/${sample.name.get()}.xml`;
  const xml = await einv.write({ invoice: sample.invoice, syntax: str('CII'), profile: sample.profile });
  fs.writeFileSync(path.join(folder, file), Buffer.from(xml.get(), 'hex'));
  list.push({ file, profile: sample.profile.get(), syntax: 'CII' });
  console.log(`einvoice-validate: ${file} (CII, ${sample.profile.get()})`);
}
// every profile of zabapdoc_cl_adoc_einv=>profiles has a file Mustang validates
const profiles = Object.values(einv.profiles.get()).map((value) => value.get());
const missing = profiles.filter((profile) => !list.some((entry) => entry.profile === profile));
if (missing.length) {
  console.error(`einvoice-validate: no sample for the profile ${missing.join(', ')}`);
  process.exit(1);
}
fs.writeFileSync(path.join(folder, 'samples.json'), `${JSON.stringify(list, null, 2)}\n`);
console.log(`einvoice-validate: ${list.length} files in ${folder}`);
