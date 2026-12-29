# abap-einvoice

Create, read and validate e-invoices purely in ABAP – XRechnung, ZUGFeRD and Factur-X.

An e-invoice is not a PDF but structured data: an XML file after the European standard EN 16931,
which a program can read without a person. In Germany every company has had to be able to receive
such invoices since 2025, and issuing them becomes mandatory in steps from 2027 on; other
countries of the EU go the same way. This repository writes and reads that XML in plain ABAP: no
add-on, no cloud service, no middleware.

> **No assurance that an invoice meets the law.** An invoice is a document of tax law. A file
> the classes write and the reference validators accept is valid for those validators - whether
> the invoice is right for the tax office, whoever issues it checks.

## E-Invoice Viewer

Inspect the parties, line items and totals of a sample invoice and check it against the library’s rules.

**[Try it in the browser](https://abap-documents.github.io/app-einvoice-viewer/)** without an SAP login.
For installation instructions and source code, see [app-einvoice-viewer](https://github.com/abap-documents/app-einvoice-viewer).

## The formats and profiles

All of them carry the same invoice - the data model of EN 16931 - in a different wrapping:

| Format | What it is |
| --- | --- |
| **XRechnung** | The German flavour of EN 16931, an XML file alone, in UBL or UN/CEFACT CII |
| **ZUGFeRD** | A PDF/A-3 a person can read, with the invoice as CII XML embedded |
| **Factur-X** | The French name of the same format as ZUGFeRD from version 2 on |

What the classes write, read and validate - the profile is a constant of
`zabapdoc_cl_adoc_einv=>profiles`:

| Profile | Specification identifier (BT-24) | CII | UBL | Validated with |
| --- | --- | --- | --- | --- |
| `EN 16931` | `urn:cen.eu:en16931:2017` | yes | yes | the rules of EN 16931 |
| `XRECHNUNG` | `urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0` | yes | yes | EN 16931 and XRechnung 3.0 |
| `EXTENDED` | `urn:cen.eu:en16931:2017#conformant#urn:factur-x.eu:1p0:extended` | yes | - | EN 16931 |
| `BASIC` | `urn:cen.eu:en16931:2017#compliant#urn:factur-x.eu:1p0:basic` | yes | - | EN 16931; what the profile has no place for |
| `BASIC WL` | `urn:factur-x.eu:1p0:basicwl` | yes | - | what the profile has no place for |
| `MINIMUM` | `urn:factur-x.eu:1p0:minimum` | yes | - | what the profile has no place for |

Document types: invoice (380), credit note (381), corrected invoice (384) and self-billed
invoice (389). CII is UN/CEFACT CII D16B, UBL is UBL 2.1.

## Install

With abapGit: this repository alone, no other package. `main` runs on ABAP Cloud and on Standard
ABAP from 7.50 on; the branch `702` is the same code downported to 7.02. What is system-specific
goes through `zabapdoc_cl_adoc_einv_context`, a copy of the context class of
[abap-util/technical-api](https://github.com/abap-util/technical-api).

| Class | What it is |
| --- | --- |
| `zabapdoc_cl_adoc_einv` | The facade: `write( )`, `read( )`, `validate( )`, `calculate( )` and the types of the model |
| `zabapdoc_cl_adoc_einv_cii`, `_ubl` | Writer and reader of CII and UBL |
| `zabapdoc_cl_adoc_einv_rule`, `_rule_de` | The rules of EN 16931 and of XRechnung |
| `zabapdoc_cl_adoc_einv_code` | The code lists: currencies, countries, units, VAT categories, ... |
| `zabapdoc_cl_adoc_einv_demo` | `invoice( )`: a complete sample invoice to try the classes with |

## Create

The invoice is one structure, `zabapdoc_cl_adoc_einv=>ty_s_invoice`: its fields are named after
what they are, the ABAP Doc of each names its business term (`number` is BT-1, `seller-name`
BT-27). `calculate( )` fills the amounts - the net amount of each line, the VAT breakdown and the
totals - from quantities, prices, allowances and charges:

```abap
DATA(ls_invoice) = VALUE zabapdoc_cl_adoc_einv=>ty_s_invoice(
  number          = `RE-2027-0001`
  issue_date      = `20270115`
  type_code       = zabapdoc_cl_adoc_einv=>type_codes-invoice
  currency        = `EUR`
  due_date        = `20270214`
  buyer_reference = `04011000-12345-34`
  seller          = VALUE #( name               = `ACME GmbH`
                             vat_id             = `DE123456789`
                             electronic_address = VALUE #( id = `invoice@acme.example` scheme = `EM` )
                             address            = VALUE #( line1 = `Example Street 1` city = `Berlin`
                                                           post_code = `10115` country = `DE` )
                             contact            = VALUE #( name  = `Accounts receivable` phone = `+49 30 1234567`
                                                           email = `ar@acme.example` ) )
  buyer           = VALUE #( name               = `Example AG`
                             electronic_address = VALUE #( id = `invoices@example.example` scheme = `EM` )
                             address            = VALUE #( line1 = `Sample Road 2` city = `Hamburg`
                                                           post_code = `20095` country = `DE` ) )
  delivery        = VALUE #( date = `20270110` )
  payment         = VALUE #( means_code = `58`
                             t_account  = VALUE #( ( id = `DE91100000000123456789` ) )
                             terms      = `Payable within 30 days net` )
  t_line          = VALUE #( ( id = `1` name = `Pump` quantity = 12 unit = `C62` net_price = `100.00`
                               vat_category = `S` vat_rate = 19 ) ) ).

" the amounts: 1200.00 net, 228.00 VAT, 1428.00 due
ls_invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ).

" an XRechnung in the CII syntax - syntax `UBL` for UBL
DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                              syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                              profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
```

`write( )` returns the XML as UTF-8 bytes. It raises `zabapdoc_cx_adoc_einv_error` for a
profile, a syntax or a document type it does not support. It does not check the invoice - that is
`validate( )`. For `MINIMUM`, `BASIC WL` and `BASIC` it leaves out what the profile has no place
for; `zabapdoc_cl_adoc_einv_cii=>left_out( )` lists it. In CII, `EN 16931` and `XRECHNUNG` hold one
preceding invoice (`t_preceding`): the first one is written and `left_out( )` lists the others. Use UBL
for a document that refers to several invoices.

To try the classes without filling a structure first, `zabapdoc_cl_adoc_einv_demo=>invoice( )`
returns a complete invoice - three lines at 19 % and 7 %, a discount, a freight charge, a SEPA
credit transfer - that breaks no rule; the workflow `einvoice_validate` hands it to the
reference validators:

```abap
DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = zabapdoc_cl_adoc_einv_demo=>invoice( )
                                              profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
```

## Read

```abap
DATA(ls_read) = zabapdoc_cl_adoc_einv=>read( lv_xml ).
```

`read( )` takes CII or UBL - it tells them by the root element - and returns the same structure.
The namespace prefixes may be any. White space (blanks, tabs, line breaks) before and behind
a code, an identifier, a number, a date or an indicator is not part of it; a text or a name keeps
its white space, and a value of white space only is no value. What the model has no place for is left out;
`zabapdoc_cl_adoc_einv_cii=>skipped( )` (or `_ubl=>skipped( )`) lists the path of each such
element after the read, and `findings( )` what the structure cannot show: an amount written with
more than 2 decimals, a missing number, a text that is no number or no date.

## Validate

```abap
" the XML: read, then checked in the profile its BT-24 names
DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate( lv_xml ).

" the data, before anything is written
lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                       profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
```

Each finding has the identifier of the rule (`BR-CO-10`, `BR-DE-15`), its severity (`ERROR` or
`WARNING`), the business term, the path of the field in the structure (`T_LINE[2]-UNIT`) and a
text. An empty table: no rule is broken. The rules are checked on the data, so they are the same
for both syntaxes:

- **EN 16931**: the business rules (BR-), the calculations (BR-CO-), the code lists (BR-CL-),
  the rules of each VAT category and the decimals of amounts (BR-DEC-), written in this repository
  from the standard.
- **The XML itself** (`validate( )` only): a number that is missing (BR-12 to BR-48), a UBL root that
  does not fit the document type (BR-CL-01), a VAT category of another tax scheme (BR-32, BR-37, BR-47,
  BR-CO-04), an empty period (BR-CO-19, BR-CO-20), the currency of a UBL amount (BR-CL-03), a date that
  is none (`CII-DT-097` in CII) and, as `XML-SCHEMA`, a text the XML schema does not take as a number
  or, in UBL, as a date. The schema is not checked beyond that, nor are the syntax rules of the two
  bindings (UBL-SR, CII-SR), such as an element that may occur once and is there twice.
- **XRechnung 3.0**: the German rules (BR-DE-) and the rules of Peppol the validator of XRechnung
  takes over, graded as that validator grades them.
- **ZUGFeRD MINIMUM, BASIC WL, BASIC**: a warning `NOT-IN-PROFILE` for each filled field the
  profile has no place for; a rounding amount in BASIC WL and BASIC is an error (BR-CO-16).

The workflow `einvoice_validate` validates the public test instances of XRechnung and of ZUGFeRD
with these classes and with the KoSIT validator: 95 of 95 get the same verdict.

## A ZUGFeRD file

ZUGFeRD and Factur-X are a PDF/A-3 with the invoice XML embedded. This repository writes the XML;
[abap-pdf](https://github.com/abap-documents/abap-pdf) prints the invoice and embeds it:

```abap
" the XML of the invoice - CII, as ZUGFeRD asks for
DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                              profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).

" the invoice printed - PDF/A wants every font embedded: a TrueType font
DATA(lo_pdf) = zabapdoc_cl_adoc_pdf=>create( unit = `mm` ).
DATA(lo_font) = lo_pdf->font_ttf( lv_ttf ).
lo_pdf->add_page( )->set_font( font = lo_font
                               size = 16 )->text( x   = 20
                                                  y   = 25
                                                  val = |Invoice { ls_invoice-number }| ).
" ... seller, buyer, lines, totals - as the layout of the company asks for

" the XML embedded: PDF/A-3b, factur-x.xml, the XMP of Factur-X
lo_pdf->attach_invoice( xml   = lv_xml
                        level = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
DATA(lv_file) = lo_pdf->render( ).
```

The profile of `write( )` and the level of `attach_invoice( )` are the same text for every
profile: `MINIMUM`, `BASIC WL`, `BASIC`, `EN 16931`, `EXTENDED` and `XRECHNUNG` (the file is
then called `xrechnung.xml`).

A received ZUGFeRD or Factur-X file is read the other way round: abap-pdf takes the embedded
files out, `read( )` reads the XML among them:

```abap
DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.

" the files embedded into the PDF - abap-pdf
DATA(lt_attachment) = zabapdoc_cl_adoc_pdf_reader=>attachments( lv_pdf ).

" the invoice: the attachment read( ) takes - CII or UBL; it raises for any other file
LOOP AT lt_attachment INTO DATA(ls_attachment).
  TRY.
      ls_invoice = zabapdoc_cl_adoc_einv=>read( ls_attachment-content ).
      lt_finding = zabapdoc_cl_adoc_einv=>validate( ls_attachment-content ).
      EXIT.
    CATCH zabapdoc_cx_adoc_einv_error ##NO_HANDLER.
  ENDTRY.
ENDLOOP.
```

The workflow `zugferd_pdf` does both for one invoice of each profile, with abap-pdf at a pinned
commit: it writes the PDF, has Mustang validate the whole file, reads it back with
`attachments( )` and `read( )` and compares the invoice with the one that went in.

## What is not supported

- **Document types** other than the four above (380, 381, 384, 389): `write( )` raises; `read( )`
  and `validate( )` take them.
- **The fields EXTENDED adds** beyond EN 16931 - listed below.
- **The own rules of MINIMUM and BASIC WL**: they are no invoices in the sense of EN 16931; only
  what the profile has no place for is reported.
- **Other versions and flavours**: XRechnung 3.0 only, not its extension or the CVD; no CIUS of
  other countries. The code lists are those of the validation artefacts of EN 16931, release
  1.3.16.
- **Rules only an XML can break**: a few rules of XRechnung and Peppol are about the XML itself
  (an empty element, an indicator that is neither true nor false); the writers never write such XML, and these rules
  have no check here.
- **Filling the invoice from SAP documents** (billing documents, FI), **sending and receiving**
  (Peppol, mail, portals) and **archiving**: not in this repository.

### The fields of ZUGFeRD EXTENDED

The profile `EXTENDED` is written with everything the model holds - the content of EN 16931 -
and its own specification identifier. The fields EXTENDED adds beyond EN 16931 are not in the
model: they are not written, and `read( )` lists them in `skipped( )` of
`zabapdoc_cl_adoc_einv_cii`. These are (the paths below `SupplyChainTradeTransaction` as
the Factur-X schema of EXTENDED names them):

- **The document**: test indicator, name, copy indicator, language, the content code of a
  note, an effective period.
- **The lines**: sub-lines (`ParentLineID`) and their status codes; more identifiers of the
  product (`ID`, `IndustryAssignedID`, `ModelID`, `BatchID`), brand and model name,
  characteristics with a type code and a measure, the class name, product instances,
  manufacturer and referenced products; the delivery terms, seller order, quotation, contract
  and other referenced documents of a line, an item seller and an ultimate customer order;
  the type code, the tax and the sequence and basis quantity of an allowance or charge on the
  gross and net price, an effective net price; charge-free, package and per-package
  quantities, the ship-to, ultimate ship-to, delivery event, despatch advice, receiving
  advice and delivery note of a line; the basis amounts and grand total of the VAT of a
  line, the description and complete date of its billing period, the sequence and basis
  quantity of its allowances and charges, more totals of the line (charges, allowances, tax,
  grand total), a preceding invoice of the line, the type code of its accounting reference.
- **The parties**: the role code, the address of the legal organisation, the type code and
  fax of a contact - for seller, buyer, tax representative, ship-to and payee; the sales
  agent, the buyer's tax representative, the product end user, the buyer agent, the
  ultimate ship-to, the ship-from, the invoicer, the invoicee and the payer.
- **Agreement and delivery**: delivery terms, a quotation, an ultimate customer order, the
  consignment, a delivery note.
- **Settlement**: the reference of the invoice issuer, a currency exchange for the VAT, the
  account name and institution of the payer's account, the basis amounts and grand total of
  a VAT breakdown, the description and complete date of the billing period, the sequence and
  basis quantity of a document allowance or charge, logistics service charges, partial
  payments, penalty and discount terms and the payee of a payment term, financial
  adjustments, the type code of the accounting reference, advance payments.

## Checked without an SAP system

Every change runs these workflows; none of them needs an SAP system, and none of them proves that
a system activates the code:

- abaplint at 7.50, as ABAP Cloud and downported to 7.02; the ABAP Unit tests under the
  transpiler, on `main` and on the downport.
- **`einvoice_validate`**: the sample invoices of the tests - every profile, in CII and, where
  the profile has it, in UBL - are given to the reference validators: the KoSIT validator with the configuration of XRechnung, and
  Mustang. Files broken on purpose have to be rejected. Then the public test instances are
  validated by the classes and by the KoSIT validator, and the verdicts compared.
- **`zugferd_pdf`**: a ZUGFeRD file for every profile, printed with abap-pdf; Mustang validates
  the whole file - PDF/A, the XMP of Factur-X, the XML and the rules of its profile. Each file is
  read back with abap-pdf and `read( )`: the same invoice has to come out.

A green run proves that the files are valid for those validators - not that an invoice is right
for the tax office.

## The work of others

| What | Licence | How it is used |
| --- | --- | --- |
| The validation rules of EN 16931 as Schematron (CEN) | EUPL 1.2 | **Not translated.** The rules are written here from the standard, with code and texts of this repository. The files run in the workflow as a check only |
| The rules of XRechnung, the validator and its test suite (KoSIT) | Apache 2.0 | May be taken over, with their notice |
| Mustang, the ZUGFeRD corpus | Apache 2.0 | Run in the workflow; instances may be taken over, with their notice |

- What is taken over is listed in `LICENSES-THIRD-PARTY.txt` in the same change.
- The text of the standard is not copied into code or documentation.
- XRechnung, ZUGFeRD and Factur-X are names of others, used here to say what the files conform
  to.
- **No warranty**: this repository gives no assurance that a file it writes meets the law.

## License

MIT - see [LICENSE](LICENSE).

## Try separate invoice cases

Start each case with a fresh `DATA(ls_invoice) = zabapdoc_cl_adoc_einv_demo=>invoice( ).`
The demo already has lines at 19 and 7 percent, a discount and freight. Check the two VAT groups in `ls_invoice-t_vat`.

| Case | Change before calling write | What to check |
| --- | --- | --- |
| Credit note | `ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.` | UBL CreditNote root and type code 381 |
| Corrected invoice | `ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-corrected.` and the corrected one in `t_preceding` | UBL Invoice root and type code 384 |
| Early payment | `ls_invoice-payment-terms = \|#SKONTO#TAGE=14#PROZENT=2.00#\n\|.` | Preserve the final line feed in the XRechnung terms |
| Rounding | `ls_invoice-totals-rounding = '0.01'.` | Recalculate and compare the amount due with the unchanged gross amount less payments plus one cent |

```abap
ls_invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ).
DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write(
    invoice = ls_invoice syntax = zabapdoc_cl_adoc_einv=>syntaxes-ubl
    profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
```

The CI comparison records false accepts, false rejects and rule IDs unique to each validator in differences.json. Compare that artifact before and after each validator upgrade. Both the count and the proportion of matching verdicts must meet the recorded baseline.

[Version history, public API and upgrade policy](CHANGELOG.md)

## 0.6.0

Compare invoice positions by ID, including unit, price, net, tax, currency and payment differences.

Use `compare( expected = reference actual = parsed )`. The texts of the findings are English; the rule of a finding (`MISSING`, `QTY`, `NET`, ...) is what a program reads. The path is the business line ID for line findings. Reordering is harmless. Comparison is separate from profile validation. Always check both invoices independently.

The weekly Validator release watch reads stable KoSIT and Mustang releases from Maven metadata and checks the XRechnung configuration and reference release. A difference or unavailable feed raises a workflow failure. Review the upstream changes and test any new pins manually.
