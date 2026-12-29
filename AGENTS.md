# AGENTS.md

Single source of truth for whoever changes this repository: e-invoices in plain ABAP -
XRechnung, ZUGFeRD and Factur-X, written, read and validated without an add-on, a cloud
service or middleware. [README.md](README.md) says what the result is, [TODO.md](TODO.md)
lists the tasks it is built by, in their order. Everything is in English: code, comments,
commit messages, documentation.

## The classes

| Object | Name | Contents |
| --- | --- | --- |
| Facade | `zabapdoc_cl_adoc_einv` | `write( )`, `read( )`, `validate( )`, the types of the model |
| CII | `zabapdoc_cl_adoc_einv_cii` | Writer and reader of UN/CEFACT CII |
| UBL | `zabapdoc_cl_adoc_einv_ubl` | Writer and reader of UBL |
| Rules | `zabapdoc_cl_adoc_einv_rule` | The business rules of EN 16931 |
| German rules | `zabapdoc_cl_adoc_einv_rule_de` | The rules of XRechnung |
| Code lists | `zabapdoc_cl_adoc_einv_code` | Currencies, countries, units, VAT categories, document types |
| Demo | `zabapdoc_cl_adoc_einv_demo` | `invoice( )`: a complete sample invoice to try the classes with |
| Context | `zabapdoc_cl_adoc_einv_context` | Copy of the context class of abap-util/technical-api |
| Exception | `zabapdoc_cx_adoc_einv_error` | Copy of the exception of abap-util/technical-api |

The names are fixed by TODO.md; do not invent others. A class name has at most 30
characters. The prefix can be swapped as a whole (`npm run rename` checks that every class
still lints after the swap `zabapdoc_<type>_adoc_` -> `znamespace_<type>_`).

## Validation

`zabapdoc_cl_adoc_einv_rule=>check( invoice )` checks the business rules of EN 16931 on
the model, so the same rules hold for both syntaxes. One private method per rule, named
after it (`br_01`, `br_co_10`, `br_s_08`); its ABAP Doc says in one sentence of this
repository what the rule demands, its message is this repository's own. The rules are
written from the standard - **the Schematron of CEN (EUPL 1.2) is not translated, its
texts are not copied.** The tests build one invoice that breaks no rule and, for every
rule, one that breaks it.

**Held by the model.** Some rules cannot be broken by data of the model, and have no
method in the rules class:

- The presence of a number - an amount, a quantity, a price or a rate is a packed number,
  never missing, and the writers write it: BR-12 (BT-106), BR-13 (BT-109), BR-14 (BT-112),
  BR-15 (BT-115), BR-22 (BT-129), BR-24 (BT-131), BR-26 (BT-146), BR-31 (BT-92), BR-36
  (BT-99), BR-41 (BT-136), BR-43 (BT-141), BR-45 (BT-116), BR-46 (BT-117), BR-48 (BT-119).
  An XML can lack one, and it would be read as 0 - so the readers report it, see "What only
  the readers see".
- A period with neither start nor end is no period in the model: BR-CO-19 (BG-14), BR-CO-20
  (BG-26). The readers report the one of an XML.

**The decimals (BR-DEC).** An amount of the model has exactly 2 decimals, so the rules
BR-DEC-01 to -28 cannot be broken by data. An XML can break them, and reading would
round the amount silently - so the readers check them: an amount written with more than
2 decimals goes into `findings( )` of `zabapdoc_cl_adoc_einv_cii` / `_ubl` under its rule
(BR-DEC-01, -02, -05, -06, -09 to -20, -23 to -25, -27, -28) and its business term, the
path being that of the element in the XML. `validate( xml )` (6.3) reports them with the
findings of the rules. The rules count the characters behind the point in the text as it
stands, so white space behind the number (`1428.00 `, or an amount with 2 decimals on a line
of its own) breaks them too; only BR-DEC-13 and -15 of CII compare the value. The amount is
read all the same.

**What only the readers see.** `findings( )` also holds, for `validate( )`:

- the numbers listed under "Held by the model" that the XML does not have, noted when their
  group closes (`missing_numbers( )`); BR-48 not for the category O. `validate( )` drops them
  for MINIMUM and BASIC WL, which have no place for most of them;
- `XML-SCHEMA`, a name of this repository: a text that is no `xs:decimal` where the schemas
  ask for a number, and in UBL a date that is no `xs:date` or not in the calendar. In CII a
  date is a text for the schema; its rule is CII-DT-097: an error when the pattern of that rule
  rejects it, a warning when it is only not in the calendar (30 February) or not covered by the
  rule. A date that is none is left out, so an issue date also breaks BR-03;
- BR-CL-01 for a code that belongs to the other root of UBL: an `Invoice` with 381, a
  `CreditNote` with 380. 81 is allowed in both. A code of neither list is found by the rules;
- what the model takes for granted or holds once (`broken_groups( )`): the tax scheme VAT of a
  VAT category (BR-32, BR-37, BR-47, BR-CO-04), an empty period (BR-CO-19, -20), the format 102
  of the issue date in CII (BR-03), the code of a second payment means (BR-CL-16).

**Where the two syntaxes differ.** The rules run on the data, so one of two readings is taken:
BR-55 (a preceding invoice without number) is an error in both, though the rule of UBL accepts
an empty `cbc:ID`; an element without value is no value here, and PEPPOL-EN16931-R008 forbids
it. BR-53 with BT-6 equal to BT-5 is an error in CII only: `validate( )` takes BT-110 as BT-111
for UBL, `validate_invoice( )` stays strict. BR-CL-22 compares in upper case.

**The code lists (BR-CL).** Checked with `zabapdoc_cl_adoc_einv_code=>exists( )`; an
empty code is no finding (whether a code must be there is a rule of its own). BR-CL-03
(the currency of an amount) has no method: an amount of the model is in BT-5 or, for
BT-111, in BT-6 - BR-CL-04 and -05 check both; the UBL reader checks the `currencyID` of
each amount. BT-8 is checked with the codes of CII the
model holds (5, 29, 72). For the lists the BR-CL rules need beyond the nine of task 1.3
the code lists class got `tax_point_code`, `object_scheme`, `note_subject`,
`identifier_scheme`, `classification`, `exemption_reason` and `mime_code`.

**The VAT rules per category.** S, Z, E, AE, K (BR-IC), G, O, L (BR-AF), M (BR-AG): rules
01 to 10 each, through shared helpers (`cat_breakdown`, `cat_identifiers`, `cat_rate`,
`cat_taxable`, `cat_tax`, `cat_exemption`); BR-IC-11, -12, BR-O-11 to -14 and BR-B-01, -02
(split payment) have methods of their own. Where the wording left room, this was taken:
the identifiers of 02 to 04 - S, Z, E, L, M: the seller's VAT identifier, tax registration
identifier or a tax representative's VAT identifier; G: VAT identifier of seller or
representative; AE: that and the buyer's VAT identifier or legal registration identifier;
K: that and the buyer's VAT identifier; O: no VAT identifier at all. A rate "not given"
(O) is a rate of zero in the model. BR-AE-10 asks for an exemption reason or code, not
for the words "Reverse charge" (they may be in any language). BR-B-01 reads "domestic
Italian" as seller and buyer in Italy. The measure of 6.4 shows where the reference
validator decides otherwise.

**The rules of XRechnung.** `zabapdoc_cl_adoc_einv_rule_de=>check( invoice )`: the rules
the validator configuration for XRechnung 3.0.2 (release 2026-08-31) checks beyond EN 16931 -
BR-DE-1 to -11, -15 to -28, -30, -31, BR-DE-TMP-32, BR-TMP-2 and the rules of Peppol it takes
over (PEPPOL-EN16931-R001, -R005, -R010, -R020, -R040 to -R042, -R046, -R055, -R061, -R110,
-R111, -R120, -R121, -R130) - graded as it grades them: BR-DE-17, -19, -20, -21, -26, -27,
-28 and R120 are warnings, the rest errors; BR-DE-TMP-32, "information" there, is a warning
here (the model has two severities). Not here:

- held by the model: BR-DE-14 (the rate, a number), BR-TMP-3 (one price base quantity),
  BR-TMP-4, -5 (one description, one attached document per supporting document);
- only the XML can break them, and the writers never do: BR-TMP-7 (dates of the format
  102), PEPPOL-EN16931-R008 (empty elements), -R043 (indicator true or false), -R044 (a
  charge on the price), -R053, -R054 (one VAT total per currency), -R101 (other referenced
  documents);
- the extension and the CVD of XRechnung (BR-DEX-*, BR-DE-CVD-*, BR-TMP-CVD-01): their
  specification identifiers are not profiles of this repository.

**validate( ).** `zabapdoc_cl_adoc_einv=>validate( xml profile )` reads the XML, takes the
findings of reading (see above) and runs `validate_invoice( )`; without a profile it takes the
one BT-24 names - a profile of ZUGFeRD by its identifier, XRECHNUNG when BT-24 names
XRechnung, else EN 16931. `validate_invoice( invoice profile )` fills an empty BT-24 from the
profile (as `write( )` would; then, for XRECHNUNG, an empty BT-23 too - an invoice read from
an XML has the BT-24 of the file, so this is for data not written yet; `validate( )` fills
nothing, a file without BT-24 breaks BR-01) and runs the rules of EN 16931, for XRECHNUNG also those of
XRechnung - and grades BR-CL-21 and BR-CL-23 as warnings there, as the custom levels of the
XRechnung configuration do. For the profiles of ZUGFeRD see "The subsets of ZUGFeRD (7.1)"
below. The example of README.md is the unit test `readme_example` of the facade: change
both together.

**Graded as the reference validator grades.** The tax amount of a VAT breakdown row
(BR-CO-17 and BR-S-09, BR-AF-09, BR-AG-09) is an error only when it is one unit of the
currency or more off the rounded product - the validation artefacts of CEN accept less -
and a warning when it is off by less but not the rounded product. BR-CO-25 is a warning:
the artefacts of release 1.3.16 do not check it. BR-49 does not count BT-83 and BT-90 as
payment instructions - in CII they stand outside the payment means. BR-51 on a card number
of more than 10 characters is a warning, as in UBL; the artefacts for CII have it as an
error, so `validate( )` raises it for a CII file.

**One row or one per rate.** BR-Z-01, BR-E-01, BR-AE-01, BR-IC-01, BR-G-01 and BR-O-01 ask for
exactly one row of the VAT breakdown, BR-S-01, BR-AF-01 and BR-AG-01 for at least one.

**The measure.** `.github/scripts/einvoice-measure.mjs` (in the workflow `einvoice_validate`)
validates every XML instance of 3.3 below 2 MB with `validate( )` and with the KoSIT
validator, in the profile of the validator's scenario (XRechnung or EN 16931; instances no
scenario takes, and those of the extension or the CVD of XRechnung, are not measured), and
compares the verdict - no error, or the validator's acceptance - and the rules that fired.
The number is recorded in `.github/einvoice-measure.json`; the workflow fails when it falls
below. **Raise it with every change that improves it.** Last result: **95 of 95** with the
same verdict (XRechnung test suite `v2026-08-31`, ZUGFeRD corpus `031269e9`). The rules
differ in one instance, both verdicts invalid: `zugferd-corpus/other/eicar.cii.xml` has
empty `CountryID` elements - the validator reports BR-CL-14 and PEPPOL-EN16931-R008, the
classes BR-09 and BR-11 (an empty element is no value in the model).

**Not decidable on data.** BR-CO-05 to BR-CO-08 ask that the reason code and the reason
text of an allowance or a charge mean the same - no program can tell; they have no method.

**Calculations.** BR-CO-10 to BR-CO-17 compare exactly, to the cent; BR-CO-17 rounds the
taxable amount times the rate half away from zero, as `calculate( )` does. BR-CO-09 takes
the country codes of `zabapdoc_cl_adoc_einv_code` and `EL` for Greece.

## The model

`zabapdoc_cl_adoc_einv=>ty_s_invoice` is the invoice: one deep structure, its fields named
after what they are. The ABAP Doc of each field names its business term. Amounts are
`ty_amount` (packed, 2 decimals), quantities `ty_quantity` and unit prices `ty_price`
(packed, 6 decimals), rates and percentages `ty_percent` (packed, 2 decimals); dates are
`d`, texts `string`. No `decfloat`: the branch `702` holds the types.

Every business term (BT) and group (BG) of the core model of EN 16931 and its field. A path
is relative to `ty_s_invoice`; `id` / `scheme` are the components of `ty_s_id`.

| Term | Field |
| --- | --- |
| BT-1 | `number` |
| BT-2 | `issue_date` |
| BT-3 | `type_code` |
| BT-5 | `currency` |
| BT-6 | `tax_currency` |
| BT-7 | `tax_point_date` |
| BT-8 | `tax_point_code` |
| BT-9 | `due_date` |
| BT-10 | `buyer_reference` |
| BT-11 | `project_ref` |
| BT-12 | `contract_ref` |
| BT-13 | `order_ref` |
| BT-14 | `sales_order_ref` |
| BT-15 | `receiving_advice_ref` |
| BT-16 | `despatch_advice_ref` |
| BT-17 | `tender_ref` |
| BT-18, BT-18-1 | `object_id-id`, `object_id-scheme` |
| BT-19 | `accounting_ref` |
| BT-20 | `payment-terms` |
| BG-1: BT-21, BT-22 | `t_note`: `subject_code`, `text` |
| BG-2: BT-23, BT-24 | `business_process`, `specification_id` |
| BG-3: BT-25, BT-26 | `t_preceding`: `number`, `issue_date` |
| BG-4 | `seller` (`ty_s_party`) |
| BT-27, BT-28 | `seller-name`, `seller-trading_name` |
| BT-29, BT-29-1 | `seller-t_id`: `id`, `scheme` |
| BT-30, BT-30-1 | `seller-legal_id-id`, `seller-legal_id-scheme` |
| BT-31, BT-32, BT-33 | `seller-vat_id`, `seller-tax_id`, `seller-legal_info` |
| BT-34, BT-34-1 | `seller-electronic_address-id`, `seller-electronic_address-scheme` |
| BG-5: BT-35, BT-36, BT-162, BT-37, BT-38, BT-39, BT-40 | `seller-address`: `line1`, `line2`, `line3`, `city`, `post_code`, `subdivision`, `country` |
| BG-6: BT-41, BT-42, BT-43 | `seller-contact`: `name`, `phone`, `email` |
| BG-7 | `buyer` (`ty_s_party`) |
| BT-44, BT-45 | `buyer-name`, `buyer-trading_name` |
| BT-46, BT-46-1 | `buyer-t_id`: `id`, `scheme` (one row) |
| BT-47, BT-47-1 | `buyer-legal_id-id`, `buyer-legal_id-scheme` |
| BT-48 | `buyer-vat_id` |
| BT-49, BT-49-1 | `buyer-electronic_address-id`, `buyer-electronic_address-scheme` |
| BG-8: BT-50, BT-51, BT-163, BT-52, BT-53, BT-54, BT-55 | `buyer-address`: `line1`, `line2`, `line3`, `city`, `post_code`, `subdivision`, `country` |
| BG-9: BT-56, BT-57, BT-58 | `buyer-contact`: `name`, `phone`, `email` |
| BG-10: BT-59 | `payee-name` |
| BT-60, BT-60-1 | `payee-t_id`: `id`, `scheme` (one row) |
| BT-61, BT-61-1 | `payee-legal_id-id`, `payee-legal_id-scheme` |
| BG-11: BT-62, BT-63 | `tax_representative-name`, `tax_representative-vat_id` |
| BG-12: BT-64, BT-65, BT-164, BT-66, BT-67, BT-68, BT-69 | `tax_representative-address`: `line1`, `line2`, `line3`, `city`, `post_code`, `subdivision`, `country` |
| BG-13: BT-70 | `delivery-party_name` |
| BT-71, BT-71-1 | `delivery-location_id-id`, `delivery-location_id-scheme` |
| BT-72 | `delivery-date` |
| BG-14: BT-73, BT-74 | `period_start`, `period_end` |
| BG-15: BT-75, BT-76, BT-165, BT-77, BT-78, BT-79, BT-80 | `delivery-address`: `line1`, `line2`, `line3`, `city`, `post_code`, `subdivision`, `country` |
| BG-16: BT-81, BT-82, BT-83 | `payment-means_code`, `payment-means_text`, `payment-remittance` |
| BG-17: BT-84, BT-85, BT-86 | `payment-t_account`: `id`, `name`, `provider_id` |
| BG-18: BT-87, BT-88 | `payment-card-number`, `payment-card-holder` |
| BG-19: BT-89, BT-90, BT-91 | `payment-mandate-id`, `payment-mandate-creditor_id`, `payment-mandate-debited_account` |
| BG-20: BT-92 ... BT-98 | `t_allowance_charge` with `charge = abap_false`: `amount`, `base_amount`, `percent`, `vat_category`, `vat_rate`, `reason`, `reason_code` |
| BG-21: BT-99 ... BT-105 | `t_allowance_charge` with `charge = abap_true`: the same fields |
| BG-22: BT-106 ... BT-115 | `totals`: `line_total`, `allowance_total`, `charge_total`, `net_total`, `vat_total`, `vat_total_tax_currency`, `gross_total`, `paid`, `rounding`, `due` |
| BG-23: BT-116 ... BT-121 | `t_vat`: `taxable_amount`, `tax_amount`, `category`, `rate`, `exemption_reason`, `exemption_code` |
| BG-24: BT-122, BT-123, BT-124 | `t_attachment`: `id`, `description`, `uri` |
| BT-125, BT-125-1, BT-125-2 | `t_attachment`: `content`, `mime_code`, `filename` |
| BG-25: BT-126, BT-127 | `t_line`: `id`, `note` |
| BT-128, BT-128-1 | `t_line`: `object_id-id`, `object_id-scheme` |
| BT-129, BT-130, BT-131 | `t_line`: `quantity`, `unit`, `net_amount` |
| BT-132, BT-133 | `t_line`: `order_line_ref`, `accounting_ref` |
| BG-26: BT-134, BT-135 | `t_line`: `period_start`, `period_end` |
| BG-27: BT-136 ... BT-140 | `t_line-t_allowance_charge` with `charge = abap_false`: `amount`, `base_amount`, `percent`, `reason`, `reason_code` |
| BG-28: BT-141 ... BT-145 | `t_line-t_allowance_charge` with `charge = abap_true`: the same fields |
| BG-29: BT-146 ... BT-150 | `t_line`: `net_price`, `price_discount`, `gross_price`, `price_base_quantity`, `price_base_unit` |
| BG-30: BT-151, BT-152 | `t_line`: `vat_category`, `vat_rate` |
| BG-31: BT-153, BT-154, BT-155, BT-156 | `t_line`: `name`, `description`, `seller_item_id`, `buyer_item_id` |
| BT-157, BT-157-1 | `t_line`: `standard_id-id`, `standard_id-scheme` |
| BT-158, BT-158-1, BT-158-2 | `t_line-t_classification`: `id`, `scheme`, `version` |
| BT-159 | `t_line`: `origin_country` |
| BG-32: BT-160, BT-161 | `t_line-t_attribute`: `name`, `value` |

There is no BT-4 in the model of the standard. Fields of `ty_s_party` that a role does not
have (a trading name of the payee, an address of the payee) are not written - except in the
profile EXTENDED, which has fields of its own for them, and the CII of a buyer's `tax_id`,
which files in the field have.

## The code lists

`zabapdoc_cl_adoc_einv_code=>exists( list code )` answers whether a code is a value of a
list; `list` is one of the constants of `zabapdoc_cl_adoc_einv_code=>list`: `currency`
(ISO 4217), `country` (ISO 3166-1 alpha-2), `unit` (UN/ECE Rec 20 and 21), `vat_category`
(UNTDID 5305), `document_type` (UNTDID 1001), `payment_means` (UNTDID 4461),
`electronic_address_scheme` (EAS), `allowance_reason` (UNTDID 5189) and `charge_reason`
(UNTDID 7161).

- **Release**: the values are those the reference validator accepts - the CEN validation
  artefacts **`validation-1.3.16`** of ConnectingEurope/eInvoicing-EN16931, the release the
  XRechnung validator configuration `v2026-08-31` uses. The constant
  `zabapdoc_cl_adoc_einv_code=>release` names it.
- **Only the code values are taken**: the codes of the ISO, UN/ECE and UNTDID lists as far
  as EN 16931 admits them. No rule, test or message text of the Schematron (EUPL 1.2) is in
  the class.
- **How they are updated**: the class is generated - never change it by hand. Clone the
  release the XRechnung validator configuration names in its `CHANGELOG.md`, move `RELEASE`
  in `.github/scripts/code-lists.mjs` to its tag and run
  `node .github/scripts/code-lists.mjs <checkout of eInvoicing-EN16931>`; then
  `npm test`.

## What it needs: the context class

The classes reach the system only through a context class and raise one exception - both
are technical-api's, and this repository carries copies:

| Here | Master in technical-api |
| --- | --- |
| `zabapdoc_cl_adoc_einv_context` - trimmed to what the classes here name | `zabaputil_cl_util_util_context` |
| `zabapdoc_cx_adoc_einv_error` | `zabaputil_cx_util_util_error` |

- **The copies are never edited here.** A fix or a method the classes need is made in
  technical-api (with its test there) and taken over with
  `npx adoc-vendor-context <technical-api checkout>`: it keeps the members
  the classes here and their tests name (`zabapdoc_cl_adoc_einv_context=>name`), the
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
test) and taken over, it lives in ONE class of this repository, `zabapdoc_cl_adoc_einv_sys`,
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
npm run rename                # the prefix swap: zabapdoc_<type>_adoc_ -> znamespace_<type>_, 0 issues
npm run auto_transpile        # ABAP -> JS
npm run unit                  # the unit tests in Node.js
npm test                      # all of the above, and the expected files in sync
npm run expected              # test/cii/*.xml into the test class of zabapdoc_cl_adoc_einv_cii
npm run downport              # rewrites src/ to 7.02 syntax - never commit the result
```

**Expected files.** The unit tests of the writer compare its XML with files under
`test/cii/`. An ABAP unit test cannot read them (abapGit installs `src/` only), so
`npm run expected` writes them into `ltcl_samples=>expected( )` of the test class, between
`" BEGIN GENERATED` and `" END GENERATED`; `npm test` fails when the two differ. A change
of the writer that changes its XML changes a file under `test/cii/` - read the diff, have
the reference validators accept the file, then `npm run expected`.

**The files for the reference validators.** `node .github/scripts/einvoice-validate.mjs
<folder>` (after `npm run auto_transpile`) writes every sample of `ltcl_samples=>samples( )`
as XML into the folder, in CII (`<name>.xml`) and in UBL (`<name>.ubl.xml`), with
`samples.json` naming profile and syntax of each file: the three invoices of the unit tests
and at least one per profile and document type. A new
sample is added there, and nowhere else.

**The public test instances.** `npm run instances` (`.github/scripts/test-instances.mjs
[folder]`) fetches the XRechnung test suite (KoSIT, tag `v2026-08-31`, commit `44c3905c`)
and the ZUGFeRD corpus (commit `031269e9`) into `test/instances/`, which git ignores. Each
is pinned by its commit id. They are never committed; the tasks that read them take them
from there. To move a version, change the commit in the script.

**The round trip.** `npm run roundtrip` (after `npm run instances` and
`npm run auto_transpile`) reads every valid CII instance of `test/instances/`, writes it in
the profile its BT-24 names and reads it again, and prints `n of m with the same data`.
Last result: **55 of 55** (XRechnung test suite `v2026-08-31`, ZUGFeRD corpus `031269e9`).
Raise the number here whenever a change improves it.

`npm run downport` rewrites `src/` in place: run it on a copy, or restore `src/` with git
afterwards.

CI on every pull request and push to `main`: the lints for Standard ABAP and ABAP Cloud
(`ABAP_STANDARD`, `ABAP_CLOUD`), the rename check (`test_rename`), the transpiled unit tests
twice (`test_unit`: as `main` ships and after the downport, linted at v702) and `sync`.
`auto_downport` pushes the downport to the branch `702` on every push to `main`, `ABAP_702`
lints it. Every action is pinned to a commit sha with the tag as a comment.

`einvoice_validate` (pull request and push to `main`) writes the files of
`einvoice-validate.mjs` (both syntaxes) and hands them to the reference validators, each pinned with its
sha256: the KoSIT validator 1.6.3 (Maven Central) with the validator configuration for
XRechnung 3.0.2, release 2026-08-31 (the zip its release on projekte.kosit.org links to),
and Mustang-CLI 2.27.0 (Maven Central). Every profile has a file - the script fails
otherwise; those of ZUGFeRD are CII only and validated by Mustang alone, as the KoSIT
configuration has no scenario for them. Any error of either fails it. Every run also gives
both two files broken on purpose and fails unless both reject them. Files and reports are
the artifact `einvoice-validate`. To move a validator: change version, URL and sha256 in
the `env` of the workflow together, and say so in the change. The downloads are kept in
the cache of GitHub Actions (`~/.cache/einvoice-tools`, `actions/cache`), the key made of
their sha256 - Maven Central answers 429 at times; a file not in the cache is downloaded,
and every file is checked against its sha256 on every run, cached or not.

`zugferd_pdf` (pull request and push to `main`) checks ZUGFeRD files as a whole: it checks
out abap-pdf (abap-documents/abap-pdf, MIT) at the commit `ABAP_PDF_COMMIT` of its `env` into
`.abap-pdf/`, and `.github/scripts/zugferd-pdf.mjs` transpiles its classes together with
those of `src/` into `node/zugferd/` (ignored by git). For one sample per profile the
script prints the invoice on a PDF/A-3b page (DejaVu Sans embedded) and attaches the XML
with `attach_invoice( level = <profile> )`; Mustang-CLI 2.27.0 then has to find each file
PDF/A compliant (veraPDF) with three parts valid and nothing invalid, and has to reject a
file whose XML is broken on purpose (BR-CO-16). abap-pdf is no part of this repository and
nothing of it is copied. To move it: change `ABAP_PDF_COMMIT` to a commit of its `main` and
say so in the change. The pinned commit has abap-pdf's prefix `zabapdoc_<type>_adoc_`, and
the script calls its classes by those names. The script also reads every PDF back as a receiver would (8.3):
`zabapdoc_cl_adoc_pdf_reader=>attachments( )` gives the embedded files - exactly one, named
`factur-x.xml` (`xrechnung.xml` for XRECHNUNG), `text/xml`, the bytes attached -, `read( )`
makes an invoice of it, which has to equal the one read from the XML before; for EN 16931,
XRECHNUNG and EXTENDED it has to equal the invoice that went in (with BT-24, and BT-23 for
XRECHNUNG, as `write( )` fills them), with nothing in `skipped( )`. It fails otherwise.

What runs without an SAP system proves that the code parses, lints and runs under the
transpiler - not that a system activates it. Say which checks ran.

## Rules

1. **Releases**: `main` is Standard ABAP from 7.50 on and ABAP Cloud; the branch `702` is
   generated - never commit to it, never commit downported source to `main`.
2. **Never `RETURNING` together with `EXPORTING` or `CHANGING`** in one method
   (`mix_returning`): it does not compile before 7.40.
3. **No SAP API in the classes** - everything system-specific goes through
   `zabapdoc_cl_adoc_einv_context`; a method it lacks is added in technical-api first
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

- **Reading a received PDF (8.3)**: no class under `src/` for it. Rule 4 forbids naming
  abap-pdf there, and taking the XML out of a PDF is abap-pdf's
  `zabapdoc_cl_adoc_pdf_reader=>attachments( )`; what is left for this repository is
  `read( )` of the content, which it has. So the reading lives where phase 8 puts what is
  done together with abap-pdf: the few lines for the caller in README (loop over the
  attachments, the first one `read( )` takes - CII or UBL; it raises for any other file, so
  the file name need not be known) and the round trip in the workflow `zugferd_pdf`. The
  lines of README pass the syntax check of the transpiler together with abap-pdf at the
  pinned commit.
- **ZUGFeRD EXTENDED (7.2)**: the model takes none of the fields EXTENDED adds beyond
  EN 16931. They are many (the schema of EXTENDED has some 1,000 element paths more than the
  one of EN 16931), and each would need a field, a writer, a reader and a test. `EXTENDED` writes what the model holds with its own
  specification identifier; `validate_invoice( )` checks the rules of EN 16931. README lists
  what is not supported, grouped as the schema groups it; `read( )` reports such fields in
  `skipped( )`.
- **The subsets of ZUGFeRD (7.1)**: `MINIMUM`, `BASIC WL` and `BASIC` are written by the
  CII writer of EN 16931; it leaves out every element (with its content) whose path below
  the root is not in the schema of the profile. The paths are generated into
  `zabapdoc_cl_adoc_einv_cii=>allowed_paths( )` by `.github/scripts/profiles.mjs` from the
  Factur-X schemas Mustang ships - never change the block by hand; to move it, set `COMMIT`
  in the script to a newer commit of mustangproject and run
  `node .github/scripts/profiles.mjs <checkout of mustangproject>`. A path the schema has
  but the profile marks as not used (Mustang warns about it) is in the list `UNUSED` of the
  script. An element written empty is written as `<name/>` - the delivery of `MINIMUM` has
  no content. `left_out( )` lists the paths left out; a zero amount the writer puts where
  EN 16931 asks for one is no field filled and is not listed. `validate_invoice( )`: for
  `BASIC` the rules of EN 16931; `MINIMUM` and `BASIC WL` are no invoices in the sense of
  EN 16931 (no lines), so only the warnings `NOT-IN-PROFILE` - the rules of their own
  schematron are not translated (Mustang checks them in the workflow). These profiles are
  CII only: UBL raises. Their samples are `ltcl_samples=>zugferd( )`; the workflow writes
  them into `zugferd/` and only Mustang validates them, the KoSIT configuration has no
  scenario for them.

- **The model (1.1)**: one deep structure, not classes; fields named after what they
  are, the business term in their ABAP Doc. One party type `ty_s_party` for seller,
  buyer, payee and tax representative. Allowances and charges in one table each (document,
  line) with a flag `charge`, as CII carries them. Quantities and unit prices take 6
  decimals, percentages 2.
- **The code lists (1.3)**: the nine lists TODO 1.3 names (allowance and charge reasons
  as two); with task 6.1.4 seven more the rules of the group BR-CL check against. The values are kept as text in one generated method per list and loaded into
  a hashed table on the first `exists( )` for that list. An unknown list raises. Codes are
  compared case-sensitively, the name of the list is not.
- **Writing CII (2.1)**: the XML is built as text, indented by two blanks, `\n` at the
  end of a line, and converted to UTF-8 by the context class. Profiles: the constants
  `zabapdoc_cl_adoc_einv=>profiles` (`EN 16931`, `XRECHNUNG`, case-insensitive); document
  types 380, 381, 384 and 389 (`type_codes`; the four in the code lists of every profile of
  Factur-X), an empty type code is written as 380, any other raises.
  For XRECHNUNG an empty BT-23 is written as `urn:fdc:peppol.eu:2017:poacc:billing:01:1.0`:
  XRechnung 3.0 asks for it. Amounts are written with 2 decimals (`1200.00`); quantities,
  prices and rates without trailing zeros (`12`, `19`, `5.5`). BT-107, BT-108 are written
  when there is an allowance or charge or the amount is not zero; BT-113, BT-114 only when
  not zero; BT-111 only when BT-6 differs from BT-5. BT-7 and BT-8 are written into every
  VAT breakdown. The category `O` writes no rate. One payment means per credit transfer
  account (BG-17), the first carries the card (BG-18) and the debited account (BT-91); BT-84
  is written as `IBANID`. An identifier without scheme is a `ram:ID`, one with scheme a
  `ram:GlobalID`. The CII D16B of EN 16931 and XRechnung holds one preceding invoice (BG-3):
  the first one is written, `left_out( )` lists the others; BASIC WL, BASIC and EXTENDED
  write all of them.
  BT-149/BT-150 go into the net price and, when there is one, the gross price. BT-11 gets
  the name `Project reference` (the schema asks for a name).
- **Writing UBL (5.1)**: built like the CII writer (text, indented, UTF-8 through the
  context class), with its own small helpers - the class names are fixed, so there is no
  shared writer class. `Invoice` for 380, 384 and 389, `CreditNote` for 381 with `CreditNoteLine` and
  `CreditedQuantity`; profiles EN 16931 and XRECHNUNG only, the ZUGFeRD profiles raise.
  BT-24 is the same identifier as in CII, BT-23 the same default for XRECHNUNG. Every
  amount carries `currencyID` (BT-5; BT-111 that of BT-6); dates are `YYYY-MM-DD`. A note
  with a subject code is written `#code#text`. BT-8 is held in the model with the codes of
  CII (5, 29, 72) and written with those of UBL (3, 35, 432). BT-14 without BT-13 writes the
  order identifier `NA` (the schema asks for one). BT-90 is a `PartyIdentification` with
  `schemeID="SEPA"` of the payee, or of the seller when there is no payee. BT-32 is a
  `PartyTaxScheme` with the scheme `FC`. A card (BG-18) gets the network `mapped-from-cii`
  (UBL asks for one, the model has none). In a credit note BT-9 is the `PaymentDueDate` of
  the first payment means (there is no `DueDate`), BT-11 an `AdditionalDocumentReference`
  of type 50 (there is no `ProjectReference`). BT-148 is the base amount of the price's
  allowance, written whenever there is a gross price. The UBL unit tests assert parts of
  the XML and the round trip (5.2); there are no expected files for UBL - the reference
  validators check the files of 3.1 in both syntaxes (5.3).
- **Both syntaxes (5.3)**: the facade writes UBL (`syntax = UBL`) and reads a UBL root
  now; until 5.3 both raised. `einvoice-validate.mjs` writes every sample in CII as
  `<name>.xml` and in UBL as `<name>.ubl.xml`, so the workflow checks both - the KoSIT
  configuration has the scenarios `EN16931 (UBL Invoice)`, `(UBL CreditNote)` and their
  XRechnung variants. The unit tests compare, for every sample and for the full invoice
  as invoice and credit note, what CII written and read gives with what UBL written and
  read gives.
- **Reading UBL (5.2)**: as reading CII - local names along the path below the root
  `Invoice` or `CreditNote`, unknown elements into `skipped( )`. Read as the writer
  writes: a `#code#text` note is split into BT-21 and BT-22 when the code is one of UNTDID
  4451 (any other note keeps its whole text - the Schematron has no rule for the code of
  a UBL note); the order identifier `NA` is
  read as no BT-13; an additional document reference without type code (or 916) is an
  attachment, of type 130 BT-18, of type 50 BT-11, any other is skipped; a
  `PartyIdentification` of the scheme `SEPA` is BT-90; `PartyName` is the trading name of
  seller and buyer and the name of payee and tax representative; a `PartyTaxScheme` of the
  scheme `VAT` is the VAT identifier, of any other the tax registration identifier
  (BT-32); the codes of BT-8 are turned into those of CII; the card network is dropped.
  A date may end with a time zone (`Z`, `+hh:mm`, `-hh:mm`, as `xs:date` allows): the date
  before it is read, the zone dropped.
  Under the transpiler a very large document is slow (the 25 MB invoice of 26,000 lines of
  the ZUGFeRD corpus does not finish within 5 minutes); on a system the sXML reader of the
  kernel does the work.
- **The round trip (4.3)**: compared field by field after `read( )`, initial values
  left out; BT-24 is not compared (the writer writes that of its profile), nor a BT-23 the
  first file did not have (XRECHNUNG adds it). The profile to write in: XRECHNUNG when BT-24
  names XRechnung, else EN 16931. Valid CII instances: all CII files of the XRechnung test
  suite, those of the ZUGFeRD corpus under `XML-Rechnung/CII` (without the one named
  `not_validating_*`) and `ZUGFeRDv2/correct` - PDFs are not read (that needs abap-pdf,
  task 8.3). The unit tests run the round trip for every sample of `ltcl_samples` and for
  the full invoice of the model test.
- **The facade read( ) (4.2)**: the syntax is the local name of the root element -
  `CrossIndustryInvoice` CII, `Invoice` or `CreditNote` UBL (raises until 5.2), any other
  raises. What was left out is asked from `zabapdoc_cl_adoc_einv_cii=>skipped( )`.
- **Reading CII (4.1)**: the sXML reader of the context class, node by node; elements
  are matched by their local names along their path from the root, so any namespace
  prefix is read. An element the model has no place for is left out with everything
  inside it, and its path (`/CrossIndustryInvoice/...`) goes into `skipped( )`; so does a
  number or a date that cannot be read, with its text behind a blank. The white space of
  XML (blank, tab, line feed, carriage return) before and behind a value is cut off
  (`trim( )`, in both readers) where the element name ends with `Code`, `ID`, `Amount`,
  `Quantity`, `Percent`, `Numeric`, `Date`, `DateTimeString` or `Indicator` - XML Schema
  collapses it for these types, the rules of EN 16931 test `normalize-space( )` - so such
  a value on a line of its own is read. A text or a name keeps its white space (BR-DE-18
  asks for the line feed behind a discount line of the payment terms; the measure has
  such instances); white space only is no value for any element (BR-06). `skipped( )` answers
  for the last `read( )` (a class attribute) - `read( )` cannot return it beside the
  invoice. Read as the writer writes: `ram:ID` and `ram:GlobalID` of a party into `t_id`;
  `SpecifiedTaxRegistration/ID` by its scheme `VA` or `FC`; `TaxTotalAmount` in another
  currency than BT-5 as BT-111; a header `AdditionalReferencedDocument` by its type code
  (916 attachment, 50 BT-17, 130 BT-18, any other skipped); several notes of a line, or
  several payment term descriptions, joined with a line feed; type code and text of the
  payment means from the first one; `ProcuringProject/Name` is read and dropped (the model
  has BT-11 only). Text values are taken as they are, numbers and dates condensed.
- **The totals (2.3)**: `calculate( )` returns the invoice with its amounts and
  overwrites what it calculates: BT-131 of every line, the amounts of allowances and
  charges that have a base and a percentage but no amount, the VAT breakdown and BT-106 to
  BT-110, BT-112, BT-115. BT-113, BT-114 and BT-111 stay as the caller gave them. Every
  amount is rounded to 2 decimals half away from zero - the rounding of an assignment to a
  packed number with 2 decimals; a line is quantity times net price over the price base
  quantity, rounded once (no rounded value in between). The tax amount of a VAT
  breakdown row is its taxable amount times its rate, rounded; it is zero for the
  categories E, Z, AE, K, G and O.
- **The test instances (3.3)**: fetched with git by commit id rather than as release
  archives - the ZUGFeRD corpus has no releases, and a commit id pins the content as a
  checksum does. The XRechnung test suite is taken from its GitHub repository at the tag
  of the release the validator configuration names. The round trip (`npm run roundtrip`)
  and the measure of 6.4 (`einvoice-measure.mjs`) read them.
- **The workflow (3.2)**: the KoSIT validator checks both profiles - its XRechnung
  configuration has a scenario `EN16931 (CII)` besides the XRechnung ones. The XRechnung
  configuration is downloaded from KoSIT's own package registry (projekte.kosit.org), the
  download its release there links to; the sha256 was taken from that download, as KoSIT
  publishes none. The check for "broken on purpose" runs in every run, so a run cannot be
  green because a check matched nothing.
- **The facade write( ) (2.2)**: `syntax` defaults to `CII`; syntax and profile are
  case-insensitive. The profile is checked before the syntax, so an unknown profile raises
  for UBL too. UBL raises until task 5.1.
- **The sample invoices (2.1)** are in the local test class `ltcl_samples` of
  `zabapdoc_cl_adoc_einv_cii`: the unit tests and `.github/scripts/einvoice-validate.mjs`
  take them from there.
- **Placeholder of task 0.1**: the facade itself, with a constant `product` (a constant
  called `name` does not transpile - it clashes with the `name` of a JavaScript class).

## Where the identifiers come from

- **Code values** of `zabapdoc_cl_adoc_einv_code`: read by `.github/scripts/code-lists.mjs`
  from `cii/schematron/codelist/EN16931-CII-codes.sch` of eInvoicing-EN16931 at the tag
  `validation-1.3.16` (the assertions BR-CL-01, -04, -14, -16, -18, -19, -20, -23, -25 name
  the list each set belongs to). The release is the one the XRechnung validator
  configuration `v2026-08-31` names in its `CHANGELOG.md`.
- **CII namespaces** (`rsm`, `ram`, `qdt`, `udt` with the suffix `:100`): `scenarios.xml` of
  the XRechnung validator configuration `v2026-08-31` (rsm, ram) and the XRechnung test
  instances `v2026-08-31` (qdt, udt). The element order: the D16B CII schema the
  configuration ships (`resources/cii/16b/xsd`).
- **Specification identifiers (BT-24)**: `urn:cen.eu:en16931:2017` and
  `urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0` - the properties
  `cen.spec.id` and `xrechnung.spec.id` of `build.xml` of the XRechnung validator
  configuration `v2026-08-31`, which its scenarios match.
- **Specification identifiers of ZUGFeRD / Factur-X**: `urn:factur-x.eu:1p0:minimum`,
  `urn:factur-x.eu:1p0:basicwl`,
  `urn:cen.eu:en16931:2017#compliant#urn:factur-x.eu:1p0:basic` and
  `urn:cen.eu:en16931:2017#conformant#urn:factur-x.eu:1p0:extended` - `Profiles.java` of
  mustangproject at commit `dfc7d46887b19f1f67af136f91e97e72150c8cf4`
  (`library/src/main/java/org/mustangproject/ZUGFeRD/Profiles.java`). The element paths of
  each profile and what EXTENDED adds: the schemas
  `validator/src/main/resources/schema/ZF_260/<profile>` of the same commit.
- **Business process (BT-23)** `urn:fdc:peppol.eu:2017:poacc:billing:01:1.0`: the value of
  every XRechnung test instance `v2026-08-31` that carries one.
- **UBL namespaces** (`Invoice-2`, `CreditNote-2`, `CommonAggregateComponents-2`,
  `CommonBasicComponents-2`): `scenarios.xml` of the XRechnung validator configuration
  `v2026-08-31`; the element order: the UBL 2.1 schema it ships (`resources/ubl/2.1/xsd`).
- **UBL bindings that differ from CII**: BT-9 of a credit note in
  `cac:PaymentMeans/cbc:PaymentDueDate` and BT-11 of a credit note as a document of type
  50 - the paths `EN16931-UBL-validation.xsl` of the configuration checks; the codes of BT-8
  in UBL (3, 35, 432) - BR-CL-06 of the UBL code lists of `validation-1.3.16`.
- **UBL values from the instances**: `TaxScheme/ID` `FC` for BT-32 (29 instances of 3.3),
  `schemeID="SEPA"` for BT-90 and the card network `mapped-from-cii` (XRechnung test suite
  `v2026-08-31`), `#code#text` for BT-21 (XRechnung test suite, `01.01_comprehensive_test_ubl.xml`).
- **Rule identifiers**: those of EN 16931 as the validation artefacts of CEN, release
  `validation-1.3.16`, name them (`cii/schematron/abstract/EN16931-CII-model.sch`,
  `codelist/EN16931-CII-codes.sch`) - the categories L and M are BR-AF and BR-AG there;
  those of XRechnung as `XRechnung-CII-validation.xsl` of the configuration `v2026-08-31`
  names them, with their flags (fatal, warning).
- **Document type codes** 916 (an attachment, BG-24), 50 (BT-17), 130 (BT-18, BT-128) and
  the tax scheme identifiers `VA` (BT-31, BT-48, BT-63) and `FC` (BT-32): the XRechnung test
  instances `v2026-08-31` (`technical-cases/cius/01.0x_comprehensive_test_uncefact.xml`).
