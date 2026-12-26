# Changelog

## 0.7.0

`compare` returns its findings in English only: the parameter `language` and the German texts are removed. Migration: drop `language = ...` from a call of `compare`; read the `rule` of a finding to show a text of your own.

Fix reading values with white space around them. An XML with every value on a line of its own, as some serializers write it, was read with its dates, rates, quantities and indicators empty (a charge became an allowance), its amounts as 0.00 and its codes with the line breaks inside, and `validate( )` reported rules the invoice does not break; a name of white space only passed BR-06. Both readers now cut the white space of XML (blank, tab, line break) off both ends of a code, an identifier, a number, a date and an indicator, as XML Schema and `normalize-space( )` in the rules of EN 16931 do. A text or a name keeps its white space; a value of white space only is no value. Migration: a code or an identifier read from an XML no longer starts or ends with white space, and an element of white space only is read as empty.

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

## 0.6.0

Compare invoice positions by ID, including unit, price, net, tax, currency and payment differences.

## 0.5.0

CII and UBL invoices, reading and validation. CI checks the count and rate of matching KoSIT verdicts.

This is the first tagged version. There is no earlier tagged API to migrate from.

## API and update policy

Start with zabapdoc_cl_adoc_einv. Public methods and types documented for these entry points and the objects they return are the supported integration surface. Context copies, test classes, demos and build scripts are internal.

Versions follow Semantic Versioning. During 0.x, incompatible API changes require a minor version bump and migration notes. Patches retain the documented API. From 1.0, incompatible changes require a major version bump. Pin a tag when installing with abapGit.

Install a release by its tag `vX.Y.Z`, or by `vX.Y.Z-702` for the matching generated 7.02 source. The build checks syntax and runs transpiled ABAP Unit tests. SAP system activation and runtime behavior are unverified.
