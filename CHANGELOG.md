# Changelog

## 0.7.1

Fix several preceding invoices (BG-3) in CII. Only the first row of `t_preceding` was written, so a ZUGFeRD credit note for three invoices named one of them, and nothing said so. BASIC WL, BASIC and EXTENDED now carry all of them. The CII of EN 16931 and XRechnung holds one: there the first one is still written, and `zabapdoc_cl_adoc_einv_cii=>left_out( )` lists the others as `.../InvoiceReferencedDocument[2]`. Use UBL for a document that refers to several invoices.

Fix a trading name (BT-28, BT-45) without a registration number in the profile MINIMUM. The writer left an empty `ram:SpecifiedLegalOrganization` in the file, and the rules of Factur-X reject it.

Fix a rounding amount (BT-114) in the profiles BASIC and BASIC WL. They have no place for it, so the amount due does not follow from the amounts in the file and the validators reject it (BR-CO-16). `validate_invoice( )` and `validate( )` report that as an error now; there was only the warning `NOT-IN-PROFILE`. Use EN 16931 for an invoice with a rounding amount.

Fix the due date of a credit note without a payment means in UBL. A `CreditNote` has the due date (BT-9) in the payment means only, so it was lost without a word. The writer now adds a payment means with the code 1 (instrument not defined) for it.

Fix reading an XML with several payment means of different codes, or in UBL with different remittance information. The model holds one; the others were dropped silently and are listed in `skipped( )` now.

`validate( )` finds more of what the reference validators reject and the data cannot show: a VAT category whose tax scheme is missing or not VAT (BR-32, BR-37, BR-47, BR-CO-04), a period without a start and an end date (BR-CO-19, BR-CO-20), a UBL amount without a currency or with one that is no code of ISO 4217 (BR-CL-03), an issue date in CII whose format is not 102 (BR-03), and an unknown code of a second payment means (BR-CL-16). Migration: an XML with such an error had no finding about it and has one now.

Writing an invoice with many lines no longer copies the whole XML for each element on an SAP system.

## 0.7.0

`compare` returns its findings in English only: the parameter `language` and the German texts are removed. Migration: drop `language = ...` from a call of `compare`; read the `rule` of a finding to show a text of your own.

Fix reading values with white space around them. An XML with every value on a line of its own, as some serializers write it, was read with its dates, rates, quantities and indicators empty (a charge became an allowance), its amounts as 0.00 and its codes with the line breaks inside, and `validate( )` reported rules the invoice does not break; a name of white space only passed BR-06. Both readers now cut the white space of XML (blank, tab, line break) off both ends of a code, an identifier, a number, a date and an indicator, as XML Schema and `normalize-space( )` in the rules of EN 16931 do. A text or a name keeps its white space; a value of white space only is no value. An amount with white space behind its 2 decimals is read, and `validate( )` reports it (BR-DEC), because the rules count that white space as decimals. Migration: a code or an identifier read from an XML no longer starts or ends with white space, and an element of white space only is read as empty.

Fix reading a UBL date with a time zone. `2027-01-15Z` or `2027-01-15+01:00` is a valid `xs:date`, but it was left out as unreadable, and `validate( )` reported BR-03 for an invoice that has an issue date. The date before the time zone is read.

Fix reading a UBL note that starts with a word between two hashes. Every such word was taken for the subject code (BT-21), so `#1 of 2# partial delivery` lost its beginning and `validate( )` reported BR-CL-08 for a file the reference validators accept. Only a code of UNTDID 4451 is split off; any other note keeps its whole text.

Fix the VAT breakdown of an invoice that is not subject to VAT. For the category O both writers left out the rate (BT-119) of the breakdown, so an XRechnung with it broke BR-DE-14 in the reference validators. The breakdown now carries the rate 0, as the XRechnung test suite writes it; a line, an allowance and a charge of the category stay without a rate (BR-O-05 to BR-O-07).

Fix a tax point date (BT-7) with several VAT rates in CII, and a payment means text (BT-82) with several credit transfer accounts in UBL. Both were written once per breakdown or account; the reference validators allow them once (CII-SR-461, UBL-SR-46). They stand in the first one only.

Fix `validate( )` for a file without a specification identifier (BT-24). The empty identifier was filled from the profile before the rules ran, so BR-01 was never reported. Only `validate_invoice( )`, for data not written yet, fills it.

Fix two rows of the VAT breakdown for one category without a rate. BR-Z-01, BR-E-01, BR-AE-01, BR-IC-01, BR-G-01 and BR-O-01 ask for exactly one row; two of them passed, although the reference validators reject the file.

Fix a payment card number given in full. BR-51 allows 10 characters at the most; `validate( )` now reports a longer one, as an error in CII and as a warning in UBL, like the reference validators.

Fix the parties in CII. For EN 16931 and XRechnung the writer wrote fields a payee, a tax representative or a buyer does not have in EN 16931, such as an address of the payee. They are left out now, as in UBL; EXTENDED, which has them, still writes them. The UBL writer no longer writes additional legal information (BT-33) for the buyer, nor an empty `cac:PartyIdentification` for an identifier row without an identifier.

Fix reading a date that is no day of the calendar. `20270230` or `2027-13-01` came through as a date; it is listed in `skipped( )` now, like any other text that is no date.

Fix reading a UBL tax scheme `vat` or a creditor identifier with the scheme `sepa` in lower case. The VAT identifier (BT-31, BT-48) was read as the tax registration identifier, the creditor identifier (BT-90) as an identifier of the party.

`write( )` takes the document types 384 (corrected invoice, `type_codes-corrected`) and 389 (self-billed invoice, `type_codes-self_billed`) in CII and in UBL. Both raised before.

Fix line amounts just below half a cent in `calculate( )`. The product was rounded to 10 decimals and then to 2, so 0.000001 x 4999.999999 gave 0.01 instead of 0.00.

`validate( )` finds what was lost in reading an XML and what the reference validators reject: a missing amount, quantity, price or rate (BR-12 to -15, -22, -24, -26, -31, -36, -41, -43, -45, -46, -48), which was taken as 0; a date that is none, such as one in month 13 (`CII-DT-097` in CII, `XML-SCHEMA` in UBL), and a text that is no number (`XML-SCHEMA`); a document type that does not fit the root of UBL, such as 381 in an `Invoice` (BR-CL-01); white space behind an amount with 2 decimals (BR-DEC). Migration: an XML with such an error had no finding about it and has one now.

`validate( )` no longer reports two things the reference validators accept: an exemption reason code in lower case (BR-CL-22), and a UBL invoice whose VAT accounting currency is the invoice currency (BR-53; for XRechnung PEPPOL-EN16931-R005 still reports it).

## 0.6.0

Compare invoice positions by ID, including unit, price, net, tax, currency and payment differences.

## 0.5.0

CII and UBL invoices, reading and validation. CI checks the count and rate of matching KoSIT verdicts.

This is the first tagged version. There is no earlier tagged API to migrate from.

## API and update policy

Start with zabapdoc_cl_adoc_einv. Public methods and types documented for these entry points and the objects they return are the supported integration surface. Context copies, test classes, demos and build scripts are internal.

Versions follow Semantic Versioning. During 0.x, incompatible API changes require a minor version bump and migration notes. Patches retain the documented API. From 1.0, incompatible changes require a major version bump. Pin a tag when installing with abapGit.

Install a release by its tag `vX.Y.Z`, or by `vX.Y.Z-702` for the matching generated 7.02 source. The build checks syntax and runs transpiled ABAP Unit tests. SAP system activation and runtime behavior are unverified.
