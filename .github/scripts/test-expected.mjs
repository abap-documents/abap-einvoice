#!/usr/bin/env node
/*
 * test-expected - the expected files of the unit tests, test/cii/*.xml, into
 * the test class of zabaputil_cl_util_einv_cii.
 *
 * An ABAP unit test cannot read a file of the repository - on an SAP system
 * abapGit installs src/ only. So the expected XML lives in test/cii/ (where
 * a person reads it and the reference validators get it) and this script
 * writes it into ltcl_samples=>expected( ), between the lines
 * `" BEGIN GENERATED` and `" END GENERATED` of
 * src/zabaputil_cl_util_einv_cii.clas.testclasses.abap.
 *
 *   node .github/scripts/test-expected.mjs           write the block
 *   node .github/scripts/test-expected.mjs --check   exit 1 when the block and
 *                                                    the files differ
 *
 * npm test runs the check; change a file in test/cii/, then run
 * `npm run expected`.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const DIR = path.join(ROOT, 'test', 'cii');
const CLASS = path.join(ROOT, 'src', 'zabaputil_cl_util_einv_cii.clas.testclasses.abap');
const check = process.argv.includes('--check');

// a line of the file as ABAP: backtick literals of at most 120 characters
// (the 7.02 editor cuts a source line of more than 255), a line feed at the end
function statements(line, first) {
  const pieces = line.match(/.{1,120}/gsu) ?? [''];
  return pieces.map((piece, i) => {
    const literal = '`' + piece.replaceAll('`', '``') + '`';
    const lf = i === pieces.length - 1 ? ' && |\\n|' : '';
    const target = first && i === 0 ? '' : 'result && ';
    return `        result = ${target}${literal}${lf}.`;
  });
}

const files = fs.readdirSync(DIR).filter((f) => f.endsWith('.xml')).sort();
const block = ['    " BEGIN GENERATED - npm run expected writes this from test/cii/*.xml', '    CASE name.'];
for (const file of files) {
  const text = fs.readFileSync(path.join(DIR, file), 'utf8');
  if (!text.endsWith('\n')) throw new Error(`${file}: no line feed at the end`);
  block.push(`      WHEN \`${file.slice(0, -4)}\`.`);
  text.slice(0, -1).split('\n').forEach((line, i) => block.push(...statements(line, i === 0)));
}
block.push('    ENDCASE.', '    " END GENERATED');

const source = fs.readFileSync(CLASS, 'utf8');
const m = /^    " BEGIN GENERATED[^\n]*\n[\s\S]*?^    " END GENERATED$/m.exec(source);
if (!m) throw new Error('test-expected: no generated block in the test class');
const next = source.slice(0, m.index) + block.join('\n') + source.slice(m.index + m[0].length);

if (check) {
  if (next !== source) {
    console.error('test-expected: the test class and test/cii/ differ - run npm run expected');
    process.exit(1);
  }
  console.log(`test-expected: ${files.length} files, in sync`);
} else {
  fs.writeFileSync(CLASS, next);
  console.log(`test-expected: ${files.length} files written into the test class`);
}
