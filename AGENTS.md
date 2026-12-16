# AGENTS.md

Single source of truth for whoever changes this repository: e-invoices in plain ABAP -
XRechnung, ZUGFeRD and Factur-X, written, read and validated without an add-on, a cloud
service or middleware. [README.md](README.md) says what the result is, [TODO.md](TODO.md)
lists the tasks it is built by, in their order. Everything is in English: code, comments,
commit messages, documentation.

## The classes

| Object | Name | Contents |
| --- | --- | --- |
| Facade | `zabaputil_cl_util_einv` | `write( )`, `read( )`, `validate( )`, the types of the model |
| CII | `zabaputil_cl_util_einv_cii` | Writer and reader of UN/CEFACT CII |
| UBL | `zabaputil_cl_util_einv_ubl` | Writer and reader of UBL |
| Rules | `zabaputil_cl_util_einv_rule` | The business rules of EN 16931 |
| German rules | `zabaputil_cl_util_einv_rule_de` | The rules of XRechnung |
| Code lists | `zabaputil_cl_util_einv_code` | Currencies, countries, units, VAT categories, document types |
| Context | `zabaputil_cl_util_einv_context` | Copy of the context class of abap-util/technical-api |
| Exception | `zabaputil_cx_util_einv_error` | Copy of the exception of abap-util/technical-api |

The names are fixed by TODO.md; do not invent others. A class name has at most 30
characters. The prefix can be swapped as a whole (`npm run rename` checks that every class
still lints after the swap `zabaputil_<type>_util_` -> `znamespace_<type>_`).

## What it needs: the context class

The classes reach the system only through a context class and raise one exception - both
are technical-api's, and this repository carries copies:

| Here | Master in technical-api |
| --- | --- |
| `zabaputil_cl_util_einv_context` - trimmed to what the classes here name | `zabaputil_cl_util_util_context` |
| `zabaputil_cx_util_einv_error` | `zabaputil_cx_util_util_error` |

- **The copies are never edited here.** A fix or a method the classes need is made in
  technical-api (with its test there) and taken over with
  `node .github/scripts/vendor-context.mjs <technical-api checkout>`: it keeps the members
  the classes here and their tests name (`zabaputil_cl_util_einv_context=>name`), the
  `class_constructor` and everything those name in turn, under the names of this
  repository. Then move `commit` in `.github/abap-util.json` to the technical-api commit
  they were taken from.
- Before writing a system call, look it up in technical-api's `API.md` (XML, UTF-8,
  dates and numbers are there). Run the script again whenever a class here names a new
  member of the context class - the copy holds only what is named.
- The workflow `sync` checks the copies against that commit with technical-api's
  `sync-check` (a change made only here fails) and reports what its `main` has more.
- Nothing else is a dependency: abapGit installs this repository alone. Nothing under
  `src/` names a class of abap-pdf.

### Needed in technical-api

What the classes here need and the context class lacks. Until it is added there (with its
test) and taken over, it lives in ONE class of this repository, `zabaputil_cl_util_einv_sys`,
one small method per missing call - no system call anywhere else. Each entry names the
signature it should get in technical-api.

- (none yet)

## The work of others

`LICENSES-THIRD-PARTY.txt` lists what of the work of others is **in** this repository, with
its notice and its licence. **Whoever takes something over adds it there in the same
change.** What the files are only checked with in a workflow (the KoSIT validator, Mustang)
is no part of the repository and is not listed there.

- **EN 16931 Schematron (CEN), EUPL 1.2: never translated into ABAP, its texts never
  copied.** A rule is written from the standard: the rule number and what it demands are
  facts, the code and the message text are this repository's own. The Schematron files run
  only inside the reference validator in a workflow.
- **XRechnung artefacts (KoSIT), Mustang and the ZUGFeRD corpus, Apache 2.0**: may be taken
  over, with their notice in `LICENSES-THIRD-PARTY.txt` in the same change.
- **Test instances from outside are downloaded at pinned versions in a workflow or a
  script, never committed.**
- The text of the standard is not copied into code or documentation.
- **No warranty**: a file the reference validators accept is valid for those validators.
  That is no assurance that an invoice meets the law; never write that it is.

## Build & Validation

```bash
npm ci
npm run lint                  # Standard ABAP (v750)
npm run lint:cloud            # ABAP Cloud
npm run rename                # the prefix swap: zabaputil_<type>_util_ -> znamespace_<type>_, 0 issues
npm run auto_transpile        # ABAP -> JS
npm run unit                  # the unit tests in Node.js
npm test                      # all of the above
npm run downport              # rewrites src/ to 7.02 syntax - never commit the result
```

`npm run downport` rewrites `src/` in place: run it on a copy, or restore `src/` with git
afterwards.

CI on every pull request and push to `main`: the lints for Standard ABAP and ABAP Cloud
(`ABAP_STANDARD`, `ABAP_CLOUD`), the rename check (`test_rename`), the transpiled unit tests
twice (`test_unit`: as `main` ships and after the downport, linted at v702) and `sync`.
`auto_downport` pushes the downport to the branch `702` on every push to `main`, `ABAP_702`
lints it. Every action is pinned to a commit sha with the tag as a comment.

What runs without an SAP system proves that the code parses, lints and runs under the
transpiler - not that a system activates it. Say which checks ran.

## Rules

1. **Releases**: `main` is Standard ABAP from 7.50 on and ABAP Cloud; the branch `702` is
   generated - never commit to it, never commit downported source to `main`.
2. **Never `RETURNING` together with `EXPORTING` or `CHANGING`** in one method
   (`mix_returning`): it does not compile before 7.40.
3. **No SAP API in the classes** - everything system-specific goes through
   `zabaputil_cl_util_einv_context`; a method it lacks is added in technical-api first
   (see "Needed in technical-api").
4. **No dependency** - abapGit installs this repository alone.
5. **The licences** decide what may be copied - see "The work of others".
6. **Identifiers come from the specification, not from memory**: namespaces, guideline
   identifiers, code values. Each one is listed under "Where the identifiers come from"
   with its source.
7. String literals use backticks; `xsdbool( )`; `NEW #( )`.
8. Every public method has ABAP Doc and a unit test.
9. **One task, one change**, in the order of TODO.md, the task ticked in the same change.
   Where a task leaves a choice open, take the simplest that meets its "Done when" and
   write the decision under "Decisions".
10. Do not widen the scope: what README lists under "Not in scope" stays out.
11. No file, comment or commit names who wrote it or how; sample data is made up
    (`ACME GmbH`, `Example AG`, the VAT id `DE123456789`).

## Decisions

Choices TODO.md left open, and what was taken.

- **Placeholder of task 0.1**: the facade itself, with a constant `product` (a constant
  called `name` does not transpile - it clashes with the `name` of a JavaScript class).

## Where the identifiers come from

- (none yet)
