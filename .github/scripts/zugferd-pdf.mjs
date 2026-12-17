#!/usr/bin/env node
/*
 * zugferd-pdf - ZUGFeRD / Factur-X files: an invoice printed as a PDF with
 * abap-pdf, its XML written by this repository embedded with attach_invoice( ).
 *
 * abap-pdf is not part of this repository. The workflow zugferd_pdf.yaml
 * checks it out at a pinned commit; this script transpiles its classes
 * together with those of this repository into node/zugferd/ (one runtime for
 * both), then, for one sample invoice per profile, writes into a folder:
 *
 *   <profile>.pdf   the invoice printed on one page - seller, buyer, lines,
 *                   totals - as PDF/A-3b, the XML attached as factur-x.xml
 *                   (xrechnung.xml for XRECHNUNG)
 *   <profile>.xml   the XML that is attached
 *
 * and reads each PDF back as a receiver would (task 8.3): attachments( ) of
 * zabaputil_cl_util_pdf_reader gives the embedded files, the XML is taken
 * out and has to be the bytes attached; read( ) of zabaputil_cl_util_einv
 * makes an invoice of it, which has to be the one read from the XML before
 * it went into the PDF - and, for EN 16931, XRECHNUNG and EXTENDED, which
 * carry all of the model, the invoice that went in (with BT-24, and BT-23
 * for XRECHNUNG, as write( ) fills them), nothing skipped. The script fails
 * otherwise.
 *   broken/en-16931.pdf
 *                   the file of EN 16931 broken on purpose: an amount due
 *                   that is not the total less the paid amount (BR-CO-16) -
 *                   Mustang has to reject it
 *
 * The samples are those of ltcl_samples=>samples( ) and =>zugferd( ), the
 * local test class of zabaputil_cl_util_einv_cii.
 *
 *   node .github/scripts/zugferd-pdf.mjs <checkout of abap-pdf> <folder> <font.ttf>
 *
 * PDF/A asks for every font to be embedded, hence the TrueType font. The
 * workflow hands the files to Mustang, which validates the PDF/A part with
 * veraPDF, the XMP of Factur-X, the XML against its schema and the rules of
 * its profile.
 */
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const [pdfCheckout, folder, fontFile] = process.argv.slice(2);
if (!pdfCheckout || !folder || !fontFile) {
  console.error('usage: node .github/scripts/zugferd-pdf.mjs <checkout of abap-pdf> <folder> <font.ttf>');
  process.exit(2);
}

// both sets of classes in one folder, transpiled together
const build = path.join(ROOT, 'node', 'zugferd');
fs.rmSync(build, { recursive: true, force: true });
const input = path.join(build, 'input');
fs.mkdirSync(input, { recursive: true });
for (const dir of [path.join(ROOT, 'src'), path.join(path.resolve(pdfCheckout), 'src')]) {
  for (const file of fs.readdirSync(dir)) {
    if (file !== 'package.devc.xml') fs.copyFileSync(path.join(dir, file), path.join(input, file));
  }
}
fs.copyFileSync(path.join(ROOT, 'src', 'package.devc.xml'), path.join(input, 'package.devc.xml'));
fs.mkdirSync(path.join(build, 'setup'));
fs.copyFileSync(path.join(ROOT, 'node', 'setup', 'setup.mjs'), path.join(build, 'setup', 'setup.mjs'));
const config = JSON.parse(fs.readFileSync(path.join(ROOT, 'node', 'setup', 'abap_transpile.json'), 'utf8'));
config.input_folder = 'node/zugferd/input';
config.output_folder = 'node/zugferd/output';
fs.writeFileSync(path.join(build, 'abap_transpile.json'), JSON.stringify(config, null, 2));
execFileSync('npx', ['abap_transpile', path.join(build, 'abap_transpile.json')], { cwd: ROOT, stdio: 'inherit' });

const output = path.join(build, 'output');
const init = await import(pathToFileURL(path.join(output, 'init.mjs')).href);
await init.initializeABAP();
const module = async (file) => import(pathToFileURL(path.join(output, 'project', file)).href);
const { zabaputil_cl_util_einv: einv } = await module('zabaputil_cl_util_einv.clas.mjs');
const { ltcl_samples: samples } = await module('zabaputil_cl_util_einv_cii.clas.testclasses.mjs');
const { zabaputil_cl_util_pdf: pdf } = await module('zabaputil_cl_util_pdf.clas.mjs');
const { zabaputil_cl_util_pdf_reader: reader } = await module('zabaputil_cl_util_pdf_reader.clas.mjs');
const { zabaputil_cl_util_einv_cii: cii } = await module('zabaputil_cl_util_einv_cii.clas.mjs');

const str = (value) => {
  const result = new abap.types.String();
  result.set(value);
  return result;
};
const num = (value) => {
  const result = new abap.types.Float();
  result.set(value);
  return result;
};
const xstr = (bytes) => {
  const result = new abap.types.XString();
  result.set(Buffer.from(bytes).toString('hex').toUpperCase());
  return result;
};
const bytes = (value) => Buffer.from(value.get(), 'hex');
const font = xstr(fs.readFileSync(fontFile));

// one sample per profile: the first one the test class has for it
const chosen = new Map();
for (const list of [await samples.samples(), await samples.zugferd()]) {
  for (const row of list.array()) {
    const sample = row.get();
    if (!chosen.has(sample.profile.get())) chosen.set(sample.profile.get(), sample);
  }
}

// the invoice on one A4 page, in mm from the top left
async function print(invoice) {
  const value = (field) => field.get().toString().trim();
  const amount = (field) => Number(field.get()).toFixed(2);
  const document = await pdf.create({ unit: str('mm') });
  const embedded = await document.get().font_ttf({ content: font });
  const page = (await document.get().add_page()).get();
  let y = 25;
  const text = async (x, val, size = 10, align = 'L') => {
    await page.set_font({ font: embedded, size: num(size) });
    await page.text({ x: num(x), y: num(y), val: str(val), align: str(align) });
  };
  const title = value(invoice.type_code) === '381' ? 'Credit note' : 'Invoice';
  await text(20, `${title} ${value(invoice.number)}`, 16);
  y += 8;
  const date = value(invoice.issue_date);
  await text(20, `Date ${date.slice(6, 8)}.${date.slice(4, 6)}.${date.slice(0, 4)}`);
  y += 10;
  await text(20, 'Seller', 8);
  await text(110, 'Buyer', 8);
  y += 5;
  for (const [field, getter] of [['name', (a) => a.name], ['line1', (a) => a.address.get().line1],
    ['city', (a) => a.address.get().city]]) {
    const seller = value(getter(invoice.seller.get()));
    const buyer = value(getter(invoice.buyer.get()));
    if (field === 'city') {
      await text(20, `${value(invoice.seller.get().address.get().post_code)} ${seller}`);
      await text(110, `${value(invoice.buyer.get().address.get().post_code)} ${buyer}`);
    } else {
      await text(20, seller);
      await text(110, buyer);
    }
    y += 5;
  }
  y += 8;
  await text(20, 'Pos', 8);
  await text(32, 'Item', 8);
  await text(140, 'Quantity', 8, 'R');
  await text(165, 'Price', 8, 'R');
  await text(190, 'Net', 8, 'R');
  y += 2;
  await page.line({ x1: num(20), y1: num(y), x2: num(190), y2: num(y) });
  y += 5;
  for (const row of invoice.t_line.array()) {
    const line = row.get();
    await text(20, value(line.id));
    await text(32, value(line.name));
    await text(140, `${Number(line.quantity.get())} ${value(line.unit)}`, 10, 'R');
    await text(165, amount(line.net_price), 10, 'R');
    await text(190, amount(line.net_amount), 10, 'R');
    y += 5;
  }
  await page.line({ x1: num(20), y1: num(y - 3), x2: num(190), y2: num(y - 3) });
  y += 3;
  const totals = invoice.totals.get();
  const currency = value(invoice.currency);
  for (const [label, field] of [['Net', totals.net_total], ['VAT', totals.vat_total], ['Total', totals.gross_total],
    ['Due', totals.due]]) {
    await text(165, label, 10, 'R');
    await text(190, `${amount(field)} ${currency}`, 10, 'R');
    y += 5;
  }
  return document;
}

fs.mkdirSync(folder, { recursive: true });
const list = [];
for (const [profile, sample] of chosen) {
  const name = profile.toLowerCase().replace(/ /g, '-');
  const xml = await einv.write({ invoice: sample.invoice, profile: str(profile) });
  fs.writeFileSync(path.join(folder, `${name}.xml`), bytes(xml));
  const document = await print(sample.invoice.get());
  await document.get().attach_invoice({ xml, level: str(profile) });
  fs.writeFileSync(path.join(folder, `${name}.pdf`), bytes(await document.get().render()));
  list.push({ file: `${name}.pdf`, profile });
  console.log(`zugferd-pdf: ${name}.pdf (${profile}, ${sample.name.get()})`);
  await readBack(name, profile, sample, xml);
}

// the PDF read back as a receiver reads it: the embedded XML out, read( )
async function readBack(name, profile, sample, xml) {
  const fail = (text) => { throw new Error(`zugferd-pdf: ${name}.pdf read back - ${text}`); };
  const file = profile === 'XRECHNUNG' ? 'xrechnung.xml' : 'factur-x.xml';
  const content = xstr(fs.readFileSync(path.join(folder, `${name}.pdf`)));
  const attachments = (await reader.attachments({ content })).array().map((row) => row.get());
  const attachment = attachments.find((a) => a.name.get() === file);
  if (attachments.length !== 1 || !attachment) fail(`one attachment ${file} expected, found ${attachments.map((a) => a.name.get()).join(', ')}`);
  if (attachment.mime.get() !== 'text/xml') fail(`mime ${attachment.mime.get()}`);
  if (attachment.content.get() !== xml.get()) fail('the XML is not the one attached');
  const read = await einv.read({ xml: attachment.content });
  if ((await cii.skipped()).array().length && !subset(profile)) fail('read( ) skipped elements');
  if (!abap.compare.eq(read, await einv.read({ xml }))) fail('read( ) gives another invoice than the XML before');
  if (!subset(profile)) {
    const expected = sample.invoice.clone();
    expected.get().specification_id.set(await cii.guideline_id({ profile: str(profile) }));
    if (profile === 'XRECHNUNG' && expected.get().business_process.get() === '') {
      expected.get().business_process.set(cii.business_process_xrechnung.get());
    }
    if (!abap.compare.eq(read, expected)) fail('read( ) gives another invoice than went in');
  }
  console.log(`zugferd-pdf: ${name}.pdf read back - ${file}, ${subset(profile) ? 'the invoice of the XML' : 'the invoice that went in'}`);
}

// the profiles that carry a part of the model only
function subset(profile) {
  return ['MINIMUM', 'BASIC WL', 'BASIC'].includes(profile);
}
// broken on purpose: the XML of EN 16931 with an amount due one cent off
const sample = chosen.get('EN 16931');
const good = bytes(await einv.write({ invoice: sample.invoice, profile: str('EN 16931') })).toString('utf8');
const broken = good.replace(/<ram:DuePayableAmount>([0-9.]+)</, (_, due) => `<ram:DuePayableAmount>${(Number(due) + 0.01).toFixed(2)}<`);
if (broken === good) throw new Error('zugferd-pdf: the broken file is not broken');
const document = await print(sample.invoice.get());
await document.get().attach_invoice({ xml: xstr(Buffer.from(broken, 'utf8')), level: str('EN 16931') });
fs.mkdirSync(path.join(folder, 'broken'), { recursive: true });
fs.writeFileSync(path.join(folder, 'broken', 'en-16931.pdf'), bytes(await document.get().render()));
console.log('zugferd-pdf: broken/en-16931.pdf (EN 16931, broken on purpose)');

fs.writeFileSync(path.join(folder, 'files.json'), `${JSON.stringify(list, null, 2)}\n`);
