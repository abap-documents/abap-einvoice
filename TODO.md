# TODO

The tasks this repository is built by, in their order. [README.md](README.md) says what the
result is; this file says how to get there. It is written so that it can be worked through
without further questions.

## How to work with this list

- **One task, one pull request.** Tick the task in the same change.
- **In the order given.** A task may rely on everything above it.
- **Everything is in English**: code, comments, commit messages, documentation.
- **A task is done when its "Done when" holds and `npm test` is green.** Say which checks ran.
  What runs without an SAP system proves that the code parses, lints and runs under the
  transpiler - not that a system activates it.
- **Where a task leaves a choice open**, take the simplest that meets "Done when" and write the
  decision into `AGENTS.md`.
- **Names are fixed here**, see "Names". Do not invent others.
- **Do not widen the scope.** What README lists under "Not in scope" stays out.

## Names

| Object | Name | Contents |
| --- | --- | --- |
| Facade | `zabapdoc_cl_adoc_einv` | `write( )`, `read( )`, `validate( )`, the types of the model |
| CII | `zabapdoc_cl_adoc_einv_cii` | Writer and reader of UN/CEFACT CII |
| UBL | `zabapdoc_cl_adoc_einv_ubl` | Writer and reader of UBL |
| Rules | `zabapdoc_cl_adoc_einv_rule` | The business rules of EN 16931 |
| German rules | `zabapdoc_cl_adoc_einv_rule_de` | The rules of XRechnung |
| Code lists | `zabapdoc_cl_adoc_einv_code` | Currencies, countries, units, VAT categories, document types |
| Context | `zabapdoc_cl_adoc_einv_context` | Copy of the context class of abap-util/technical-api |
| Exception | `zabapdoc_cx_adoc_einv_error` | Copy of the exception of abap-util/technical-api |

A class name has at most 30 characters. The prefix can be swapped as a whole later
(`npm run rename` checks that every class still lints after the swap) - so build with these.

## Rules that hold for every task

1. `main` is Standard ABAP from 7.50 on and ABAP Cloud; the branch `702` is generated. Never
   commit to `702`, never commit downported source to `main`.
2. Never `RETURNING` together with `EXPORTING` or `CHANGING` in one method.
3. **No SAP API in the classes.** Everything system-specific goes through
   `zabapdoc_cl_adoc_einv_context`. A method it lacks is added in technical-api first, with its
   test there, and then taken over.
4. **No dependency.** abapGit installs this repository alone. Nothing under `src/` names a class
   of abap-pdf.
5. **The licences** - they decide what may be copied:
   - The Schematron files of EN 16931 are under EUPL 1.2. **Never translate them into ABAP and
     never copy their texts.** Write each rule from the standard: the rule number and what it
     demands are facts, the code and the message text are this repository's own.
   - The rules and test instances of XRechnung, Mustang and the ZUGFeRD corpus are under Apache
     2.0. They may be taken over; then their notice goes into `LICENSES-THIRD-PARTY.txt` in the
     same change.
   - Never copy text of the standard into code or documentation.
6. **Identifiers come from the specification, not from memory**: namespaces, guideline
   identifiers, code values. Where this file names one, check it against the specification and
   the reference validators before relying on it.
7. String literals use backticks; `xsdbool( )`; `NEW #( )`.
8. Every public method has ABAP Doc and a unit test.

## 0 - The repository

- [x] **0.1 Build setup.** Take the setup of
  [abap-documents/abap-pdf](https://github.com/abap-documents/abap-pdf) as the template: `package.json`
  with its scripts (`lint`, `lint:cloud`, `rename`, `auto_transpile`, `unit`, `test`,
  `downport`), `abaplint.jsonc`, `.github/abaplint/` (ABAP Cloud, 7.02, rename), `node/setup/`,
  `.abapgit.xml`, `.gitignore`.
  *Done when:* `npm ci && npm test` is green with one placeholder class under `src/`.
- [x] **0.2 Workflows.** As abap-pdf has them: the lints for Standard ABAP and ABAP Cloud, the
  rename check, the transpiled unit tests as `main` ships and after the downport, the push of
  the downport to the branch `702`, the lint of `702`. Every action pinned to a commit sha with
  the tag as a comment.
  *Done when:* all workflows that run on a pull request are green. `auto_downport` and
  `ABAP_702` run only after a push to `main` (or to `702`) and cannot be checked on a pull
  request.
- [x] **0.3 The context class.** Take over `zabapdoc_cl_adoc_einv_context` and
  `zabapdoc_cx_adoc_einv_error` as copies from abap-util/technical-api, trimmed to the methods
  the classes here name - with `.github/scripts/vendor-context.mjs`, `.github/abap-util.json`
  and the workflow `sync` as in abap-pdf. The copies are never edited here.
  *Done when:* the script reproduces the copies, and the sync check fails for a change made
  only here.
- [x] **0.4 `LICENSES-THIRD-PARTY.txt`.** The notice and licence of technical-api for the copies.
- [x] **0.5 `AGENTS.md` and `CLAUDE.md`.** `AGENTS.md` is the single source of truth: what the
  repository is, the classes, the rules above, build and validation, the decisions taken.
  `CLAUDE.md` only points to it.

## 1 - The model

- [x] **1.1 The types of the invoice** in `zabapdoc_cl_adoc_einv`: `ty_s_invoice` with the
  header (number, type code, issue date, due date, currency, buyer reference, order and
  contract references, notes), `ty_s_party` for seller, buyer, payee and tax representative
  (name, identifiers, VAT id, address, contact, electronic address), delivery, payment
  (means, account, mandate, terms), document level allowances and charges, the VAT breakdown,
  the totals, attachments, and `ty_t_line` with the lines (id, quantity, unit, net amount,
  price, item name and description, identifiers, VAT category and rate, period, line
  allowances and charges).
  - Every field of the core model of EN 16931 has a place: all business terms and groups.
  - Fields are named after what they are; the ABAP Doc of each field names its business term
    (`BT-1`, `BG-4`), so that a rule and a mapping can be traced.
  - Amounts are packed numbers with 2 decimals; quantities and unit prices are packed numbers
    with at least 4. No `decfloat` - the branch `702` has to hold the type.
  - Dates are `d`, texts are `string`.

  *Done when:* a test builds a full invoice with `VALUE #( )`, and a list in `AGENTS.md` maps
  every business term to its field.
- [x] **1.2 `ty_s_finding` / `ty_t_finding`**: rule id, severity (error, warning), the business
  term, the path of the field in the model, the text.
- [x] **1.3 `zabapdoc_cl_adoc_einv_code`.** The code lists the rules check against: currency,
  country, unit of measure, VAT category, document type, payment means, electronic address
  scheme, allowance and charge reason. One method `exists( list code )` and one constant per
  list. The values are in the class; write into `AGENTS.md` which release of the lists they
  are and how they are updated.

## 2 - Writing CII

- [x] **2.1 `zabapdoc_cl_adoc_einv_cii=>write( invoice profile )`** returns the XML as an
  `xstring` in UTF-8: the root `CrossIndustryInvoice` with its namespaces, the document context
  with the guideline identifier of the profile, the exchanged document, the supply chain trade
  transaction with lines, agreement, delivery and settlement. Element order as the schema
  demands. Empty optional fields write no element. Amounts with 2 decimals and a dot, dates in
  the format code 102.
  - Profiles in this task: `EN 16931` and `XRECHNUNG`.
  - Document types in this task: invoice (380) and credit note (381).

  *Done when:* unit tests compare the XML of three invoices - minimal, with allowances and
  charges, with several VAT rates - against expected files under `test/`. An ABAP unit test
  cannot read a file of the repository (abapGit installs `src/` only): `npm run expected`
  writes the files into the test class, and `npm test` fails when the two differ.
- [x] **2.2 `zabapdoc_cl_adoc_einv=>write( invoice syntax profile )`**: the facade; `syntax` is
  `CII` or `UBL` (UBL raises until 5.1), raises for an unknown profile.
- [x] **2.3 The totals.** `zabapdoc_cl_adoc_einv=>calculate( invoice )` fills line net amounts,
  the VAT breakdown and the document totals from quantities, prices, allowances and charges,
  rounded as the standard says. A caller may fill them itself; then `validate( )` checks them.
  *Done when:* tests cover rounding at the half cent, several VAT rates, document level
  allowances, a prepaid amount.

## 3 - The reference validators in a workflow

- [x] **3.1 `.github/scripts/einvoice-validate.mjs`** writes XML files with the transpiled
  classes - the invoices of the unit tests and at least one per profile and document type -
  into a folder.
- [x] **3.2 Workflow `einvoice_validate.yaml`.** Downloads the KoSIT validator with the
  configuration of XRechnung and Mustang-CLI, each at a pinned version with its sha256, and
  validates every file of 3.1. Any error fails the workflow; the report is uploaded as an
  artifact.
  *Done when:* the workflow is green, and a file broken on purpose in a test run makes it red.
- [x] **3.3 The public test instances.** A script downloads the XRechnung test suite and the
  ZUGFeRD corpus at pinned versions into a folder that is ignored by git - they are not
  committed. Later tasks read them from there. The XRechnung test suite holds valid
  instances only; instances with a known error are in the ZUGFeRD corpus (and in the test
  instances of the XRechnung validator configuration, Apache 2.0) - what 6.4 compares
  verdicts on.

## 4 - Reading CII

- [x] **4.1 `zabapdoc_cl_adoc_einv_cii=>read( xml )`** returns `ty_s_invoice`. Namespace
  prefixes may differ from the ones the writer uses. An element the model has no place for is
  skipped: `read( )` returns the invoice, a second method `skipped( )` the list of what was left
  out.
- [x] **4.2 `zabapdoc_cl_adoc_einv=>read( xml )`** detects the syntax from the root element.
- [x] **4.3 Round trip.** Written, read, the same data - for every invoice of the unit tests.
  Read, written, read again, the same data - for every valid CII instance of 3.3; the script
  prints how many of how many.
  *Done when:* the second number is written into `AGENTS.md` with the instances that differ and
  why.

## 5 - UBL

- [x] **5.1 `zabapdoc_cl_adoc_einv_ubl=>write( invoice profile )`**: root `Invoice` for an
  invoice, `CreditNote` for a credit note, with their namespaces, customization and profile
  identifier. Only the profiles that exist in UBL: `EN 16931` and `XRECHNUNG`; the profiles of
  ZUGFeRD raise.
- [x] **5.2 `zabapdoc_cl_adoc_einv_ubl=>read( xml )`.**
- [x] **5.3 Both ways.** The files of 3.1 are written in UBL too and validated by 3.2. An
  invoice written as CII and read, and the same written as UBL and read, give the same data.

## 6 - Validation in ABAP

- [x] **6.1 `zabapdoc_cl_adoc_einv_rule=>check( invoice )`** returns `ty_t_finding`. One method
  per rule, named after it (`br_01`, `br_co_10`, `br_s_08`); its ABAP Doc says in one sentence
  of this repository's own what the rule demands. In this order, each group a pull request:
  1. The presence rules (`BR-01` ...).
  2. The conditions and calculations (`BR-CO-*`).
  3. The decimals (`BR-DEC-*`).
  4. The code lists (`BR-CL-*`).
  5. The VAT rules per category (`BR-S-*`, `BR-Z-*`, `BR-E-*`, `BR-AE-*`, `BR-IC-*`, `BR-G-*`,
     `BR-O-*`, and the remaining categories).

  *Done when:* every rule has a test with an invoice that breaks it and one that does not.
  Rules the model cannot break (the presence of a number, the decimals of an amount, a
  period without dates) have no method; the readers check the decimals (BR-DEC) when they
  read XML. The rule identifiers are those of the CEN validation artefacts - the categories
  L and M are BR-AF and BR-AG there. AGENTS.md lists all of this.
- [x] **6.2 `zabapdoc_cl_adoc_einv_rule_de=>check( invoice )`**: the rules of XRechnung
  (`BR-DE-*` and the ones that follow them), with errors and warnings as that specification
  says.
- [x] **6.3 `zabapdoc_cl_adoc_einv=>validate( xml profile )`** reads the XML and runs the rules
  the profile asks for; `validate_invoice( invoice profile )` does the same for data.
- [x] **6.4 The measure.** A script validates every instance of 3.3 with the ABAP classes and
  with the reference validator and compares: valid or not, and which rules fired. It prints
  `n of m with the same verdict` and writes the differences into a file. The workflow fails
  when the number falls below the one recorded in the repository; raise the recorded number
  with every pull request that improves it.
  *Done when:* the script runs in the workflow and the number is recorded.

## 7 - The other profiles of ZUGFeRD

- [x] **7.1 `BASIC`, `BASIC WL`, `MINIMUM`.** Each is a subset: the writer leaves out what the
  profile has no place for; `validate( )` reports a filled field that the profile does not
  carry as a warning.
- [x] **7.2 `EXTENDED`.** The fields beyond EN 16931 that the profile adds - decide which of
  them the model takes and list the rest as not supported in README.
- [x] **7.3** The files of 3.1 cover every profile and are validated by Mustang.

## 8 - Together with abap-pdf

- [x] **8.1 A ZUGFeRD file in the workflow.** A script outside `src/` checks out abap-pdf at a
  pinned commit, prints an invoice as a PDF with it, embeds the XML of this repository with
  `attach_invoice( )` and has Mustang validate the whole file.
  *Done when:* the workflow is green for the profiles `EN 16931` and `XRECHNUNG`.
- [x] **8.2 README.** The few lines of ABAP that make a ZUGFeRD file from an invoice.
- [x] **8.3 Reading a received PDF** needs a method in abap-pdf that returns the attachments of
  a file. That is a task of abap-pdf, not of this repository; once it exists, add the lines to
  README.

## 9 - Documentation

- [x] **9.1 README.** Replace the plan by the documentation of what exists: create, read,
  validate, the profiles and syntaxes supported, what is not supported, the note that no
  conformity with the law is assured.
- [x] **9.2 A sample invoice.** `zabapdoc_cl_adoc_einv_demo=>invoice( )` returns a complete
  invoice to try the classes with.

- [x] Compare invoice positions by ID, including unit, price, net, tax, currency and payment differences.
