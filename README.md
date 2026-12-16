# abap-einvoice

Create, read and validate e-invoices purely in ABAP – XRechnung, ZUGFeRD and Factur-X.

> **Status: plan.** Nothing is built yet. This file says what the project is going to be;
> [TODO.md](TODO.md) is the list of tasks it is built by, in their order.

## What it is for

An e-invoice is not a PDF but structured data: an XML file after the European standard EN 16931,
which a program can read without a person. In Germany every company has had to be able to receive
such invoices since 2025, and issuing them becomes mandatory in steps from 2027 on; other
countries of the EU go the same way.

This repository writes and reads that XML in plain ABAP: no add-on, no cloud service, no
middleware.

## The formats

All of them carry the same invoice - the data model of EN 16931 - in a different wrapping:

| Format | What it is |
| --- | --- |
| **XRechnung** | The German flavour of EN 16931, an XML file alone. Two syntaxes are allowed: UBL and UN/CEFACT CII |
| **ZUGFeRD** | A PDF/A-3 a person can read, with the invoice as CII XML embedded. Profiles from MINIMUM to EXTENDED; from the profile EN 16931 on it is a full invoice |
| **Factur-X** | The French name of the same format as ZUGFeRD from version 2 on |

## What it does

- **Create**: an invoice as ABAP data goes in, the XML comes out - in CII or UBL, for the profile
  asked for.
- **Read**: an XML in either syntax goes in, the same ABAP data comes out.
- **Validate**: the business rules of EN 16931 and the German rules of XRechnung, each finding
  with the number of its rule, the field it is about and a text.
- **With a PDF**: together with [abap-pdf](https://github.com/abap-util/abap-pdf), which embeds
  the XML into a PDF/A-3 as ZUGFeRD and Factur-X ask for.

```abap
DATA(ls_invoice) = VALUE zabaputil_cl_util_einv=>ty_s_invoice(
  number     = `RE-2027-0001`
  issue_date = `20270115`
  currency   = `EUR`
  seller     = VALUE #( name = `ACME GmbH` vat_id = `DE123456789` )
  buyer      = VALUE #( name = `Example AG` )
  t_line     = VALUE #( ( id = `1` name = `Pump` quantity = 12 unit = `C62` net_price = `100.00` vat_rate = 19 ) ) ).

" the XML - an XRechnung in the CII syntax
DATA(lv_xml) = zabaputil_cl_util_einv=>write( invoice = ls_invoice
                                    syntax  = `CII`
                                    profile = `XRECHNUNG` ).

" what is wrong with it, if anything
DATA(lt_finding) = zabaputil_cl_util_einv=>validate( lv_xml ).

" and back
DATA(ls_read) = zabaputil_cl_util_einv=>read( lv_xml ).

" a ZUGFeRD file: abap-pdf prints the invoice and embeds the XML
lo_pdf->attach_invoice( xml   = lv_xml
                        level = `EN 16931` ).
```

## How it is built

### One model, two syntaxes

The centre is the invoice as ABAP data: the business terms and groups of EN 16931, one structure.
Around it:

| Part | Does |
| --- | --- |
| Model | The invoice as data, its code lists (currencies, countries, units, VAT categories, document types) |
| Writer CII, writer UBL | Model to XML |
| Reader CII, reader UBL | XML to model |
| Validation | The rules, checked on the model - so the same rules hold for both syntaxes |

### No SAP API in the classes

What is system-specific goes through a copy of the context class of
[abap-util/technical-api](https://github.com/abap-util/technical-api), trimmed to what is needed.
abapGit installs this repository alone; abap-pdf is needed only for the PDF of a ZUGFeRD file.

### Releases

`main` runs on ABAP Cloud and on Standard ABAP from 7.50 on; the branch `702` is generated from
it.

### What abap-pdf already has, and what it lacks

- **There**: `attach_invoice( )` - PDF/A-3b, the XML attached as `factur-x.xml` or
  `xrechnung.xml`, the XMP of Factur-X, for the levels MINIMUM, BASIC WL, BASIC, EN 16931, EXTENDED
  and XRECHNUNG. Checked by veraPDF and Mustang.
- **Missing**: taking the XML out of a PDF that was received. Its reader imports pages and reads
  text, not attachments. That is added in abap-pdf.

## Checked without an SAP system

- abaplint at 7.50, as ABAP Cloud and downported to 7.02; the ABAP Unit tests under the
  transpiler.
- **Every XML the tests write is given to the reference validators** in a workflow: the KoSIT
  validator with the configuration of XRechnung, and Mustang.
- **The other way round**: the public test instances - valid ones and ones with a known error -
  are read and validated by the ABAP classes, and the verdict is compared with that of the
  reference validator. The progress is a number: so many of so many instances with the same
  verdict.

A green run proves that the XML is valid for those validators - not that an invoice is right for
the tax office.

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
- **No warranty**: an invoice is a document of tax law. This repository gives no assurance that
  a file it writes meets the law - whoever issues the invoice checks that.

## Not in scope

- **Filling the invoice from SAP documents** (billing documents, FI). It differs from system to
  system and cannot be tested without one - a package of its own, later.
- **Sending and receiving**: Peppol, mail, portals.
- **Archiving.**
- **The PDF itself**: that is abap-pdf.

## Steps

1. **Model and CII writer** for the profiles EN 16931 and XRECHNUNG, valid for the KoSIT validator
   and Mustang in the workflow.
2. **Validation in ABAP**: the rules of EN 16931, then the German ones.
3. **CII reader**, and the round trip: written, read, the same data.
4. **UBL** writer and reader.
5. **The other profiles**: BASIC, BASIC WL, MINIMUM, EXTENDED.
6. **With abap-pdf**: a sample that prints an invoice as ZUGFeRD, and the XML taken out of a PDF
   that was received.
7. **Later**: the invoice from SAP documents, the rules of other countries.

## Open questions

- **The model**: fields named after what they are (`seller-name`) or after the standard (`BT-27`)?
  One deep structure, or classes?
- **Code lists**: they are in the classes and change with every release of the standard. How are
  they updated, and may a system use its own tables instead?
- **Versions**: XRechnung gets a new version about once a year. One version at a time, or several
  side by side?
- **Amounts**: the standard has rules for rounding and sums. Which type holds an amount down to
  7.02?
- **Which documents first**: invoice and credit note - and corrections, prepayments, partial
  invoices?

## License

MIT - see [LICENSE](LICENSE).
