#!/usr/bin/env node
/*
 * profiles - the elements the profiles MINIMUM, BASIC WL and BASIC of
 * ZUGFeRD / Factur-X have a place for, into the CII class.
 *
 * Each of these profiles is a subset of the CII of EN 16931; its XML schema
 * says which elements it carries. This script reads the schemas of the three
 * profiles from a checkout of Mustang (mustangproject, Apache 2.0, the
 * folder validator/src/main/resources/schema/ZF_260/) and writes the path of
 * every element they declare - local names from below the root, separated by
 * / - into zabaputil_cl_util_einv_cii=>allowed_paths( ), between the lines
 * `" BEGIN GENERATED` and `" END GENERATED`. Only the element names are
 * taken, no file.
 *
 *   node .github/scripts/profiles.mjs <checkout of ZUGFeRD/mustangproject>
 *
 * The commit the paths were read from is in COMMIT below; AGENTS.md says how
 * to move it.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const COMMIT = 'dfc7d46887b19f1f67af136f91e97e72150c8cf4';
const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const CLASS = path.join(ROOT, 'src', 'zabaputil_cl_util_einv_cii.clas.abap');
const checkout = process.argv[2];
const base = checkout && path.join(checkout, 'validator', 'src', 'main', 'resources', 'schema', 'ZF_260');
if (!base || !fs.existsSync(base)) {
  console.error('usage: node .github/scripts/profiles.mjs <checkout of mustangproject>');
  process.exit(2);
}

// the profile, the folder of its schema, the constant of its specification identifier
const PROFILES = [
  ['MINIMUM', 'MINIMUM', 'guideline-minimum'],
  ['BASIC WL', 'BASIC-WL', 'guideline-basic_wl'],
  ['BASIC', 'BASIC', 'guideline-basic'],
];

// paths the schema has, but the profile marks as not used: Mustang warns about them
// (FX-SCH-R-001535 for MINIMUM) - left out as well
const UNUSED = {
  MINIMUM: ['SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress'],
};

// the namespace prefix of a schema file, by the name of its namespace
const PREFIX = [['UnqualifiedDataType', 'udt'], ['QualifiedDataType', 'qdt'],
  ['ReusableAggregateBusinessInformationEntity', 'ram']];

// the xs: elements of a schema file as a tree: { tag, attrs, children }
function tree(text) {
  const root = { tag: 'root', attrs: {}, children: [] };
  const stack = [root];
  for (const m of text.matchAll(/<(\/?)xs:(\w+)((?:\s+[\w:]+="[^"]*")*)\s*(\/?)>/g)) {
    if (m[1]) { stack.pop(); continue; }
    const attrs = Object.fromEntries([...m[3].matchAll(/([\w:]+)="([^"]*)"/g)].map((a) => [a[1], a[2]]));
    const node = { tag: m[2], attrs, children: [] };
    stack.at(-1).children.push(node);
    if (!m[4]) stack.push(node);
  }
  return root;
}

// the complex types of a schema: prefix:name -> node
function types(dir) {
  const result = new Map();
  for (const file of fs.readdirSync(dir).filter((f) => f.endsWith('.xsd'))) {
    const prefix = PREFIX.find(([part]) => file.includes(part))?.[1] ?? 'rsm';
    for (const node of tree(fs.readFileSync(path.join(dir, file), 'utf8')).children[0]?.children ?? []) {
      if (node.tag === 'complexType') result.set(`${prefix}:${node.attrs.name}`, node);
    }
  }
  return result;
}

// the xs:element below a node, through sequence, choice and the like - not into the
// type an element defines inline
function elements(node) {
  return node.children.flatMap((child) => {
    if (child.tag === 'element') return [child];
    if (child.tag === 'annotation' || child.tag === 'attribute') return [];
    return elements(child);
  });
}

function paths(dir) {
  const known = types(dir);
  const out = [];
  const walk = (type, prefix, depth) => {
    for (const element of type ? elements(type) : []) {
      const p = prefix + element.attrs.name;
      out.push(p);
      const child = element.attrs.type
        ? known.get(element.attrs.type)
        : element.children.find((c) => c.tag === 'complexType');
      if (depth < 15) walk(child, `${p}/`, depth + 1);
    }
  };
  walk(known.get('rsm:CrossIndustryInvoiceType'), '', 0);
  return out;
}

const block = [`    " BEGIN GENERATED - .github/scripts/profiles.mjs, the schemas of Mustang ${COMMIT}`, '    CASE profile.'];
for (const [name, folder, constant] of PROFILES) {
  const unused = UNUSED[name] ?? [];
  const list = paths(path.join(base, folder)).filter((p) => !unused.some((u) => p === u || p.startsWith(`${u}/`)));
  if (!list.length) throw new Error(`${name}: no element`);
  block.push(`      WHEN ${constant}.`, `        " ${name}: ${list.length} elements`);
  for (const p of list) block.push(`        INSERT \`${p}\` INTO TABLE result.`);
  console.log(`profiles: ${name} - ${list.length} elements`);
}
block.push('    ENDCASE.', '    " END GENERATED');

const source = fs.readFileSync(CLASS, 'utf8');
const m = /^    " BEGIN GENERATED[^\n]*\n[\s\S]*?^    " END GENERATED$/m.exec(source);
if (!m) throw new Error('profiles: no generated block in the CII class');
fs.writeFileSync(CLASS, source.slice(0, m.index) + block.join('\n') + source.slice(m.index + m[0].length));
