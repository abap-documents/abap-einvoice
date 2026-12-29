"! <p class="shorttext synchronized">einvoice - write, read and validate</p>
"! The facade of the e-invoice classes and the types of the model: the invoice of
"! EN 16931 as ABAP data. Every field is named after what it is; its ABAP Doc names
"! the business term (BT-n) or business group (BG-n) it holds, so that a rule and a
"! mapping can be traced. AGENTS.md lists every business term with its field.
CLASS zabapdoc_cl_adoc_einv DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.



    "! The name of the package, for a caller that asks what is installed
    CONSTANTS product TYPE string VALUE `abap-einvoice`.

    CONSTANTS:
      "! The syntaxes of write( )
      BEGIN OF syntaxes,
        "! UN/CEFACT Cross Industry Invoice
        cii TYPE string VALUE `CII`,
        "! OASIS Universal Business Language
        ubl TYPE string VALUE `UBL`,
      END OF syntaxes.

    CONSTANTS:
      "! The profiles of write( )
      BEGIN OF profiles,
        "! EN 16931 - the core invoice of the European standard
        en16931   TYPE string VALUE `EN 16931`,
        "! XRechnung - the German CIUS of EN 16931
        xrechnung TYPE string VALUE `XRECHNUNG`,
        "! ZUGFeRD / Factur-X MINIMUM - no invoice in the sense of EN 16931, CII only
        minimum   TYPE string VALUE `MINIMUM`,
        "! ZUGFeRD / Factur-X BASIC WL - no lines, no invoice in the sense of EN 16931, CII only
        basic_wl  TYPE string VALUE `BASIC WL`,
        "! ZUGFeRD / Factur-X BASIC - a subset of EN 16931, CII only
        basic     TYPE string VALUE `BASIC`,
        "! ZUGFeRD / Factur-X EXTENDED - EN 16931 and more, CII only; the model holds the
        "! EN 16931 part, see README
        extended  TYPE string VALUE `EXTENDED`,
      END OF profiles.

    CONSTANTS:
      "! The document types of BT-3 the writers support
      BEGIN OF type_codes,
        "! Commercial invoice
        invoice     TYPE string VALUE `380`,
        "! Credit note
        credit_note TYPE string VALUE `381`,
        "! Corrected invoice
        corrected   TYPE string VALUE `384`,
        "! Self-billed invoice
        self_billed TYPE string VALUE `389`,
      END OF type_codes.

    "! An amount: 2 decimals
    TYPES ty_amount   TYPE p LENGTH 16 DECIMALS 2.
    "! A quantity: 6 decimals
    TYPES ty_quantity TYPE p LENGTH 16 DECIMALS 6.
    "! A unit price: 6 decimals
    TYPES ty_price    TYPE p LENGTH 16 DECIMALS 6.
    "! A percentage - a VAT rate, the percentage of an allowance or a charge
    TYPES ty_percent  TYPE p LENGTH 8 DECIMALS 2.

    TYPES:
      "! An identifier with the identifier of its scheme
      BEGIN OF ty_s_id,
        "! The identifier
        id     TYPE string,
        "! The identifier of its scheme (BT-n-1)
        scheme TYPE string,
      END OF ty_s_id.
    "! Identifiers with their schemes
    TYPES ty_t_id TYPE STANDARD TABLE OF ty_s_id WITH EMPTY KEY.

    TYPES:
      "! A postal address - BG-5 (seller), BG-8 (buyer), BG-12 (tax representative),
      "! BG-15 (deliver to)
      BEGIN OF ty_s_address,
        "! Address line 1 - BT-35, BT-50, BT-64, BT-75
        line1       TYPE string,
        "! Address line 2 - BT-36, BT-51, BT-65, BT-76
        line2       TYPE string,
        "! Address line 3 - BT-162, BT-163, BT-164, BT-165
        line3       TYPE string,
        "! City - BT-37, BT-52, BT-66, BT-77
        city        TYPE string,
        "! Post code - BT-38, BT-53, BT-67, BT-78
        post_code   TYPE string,
        "! Country subdivision - BT-39, BT-54, BT-68, BT-79
        subdivision TYPE string,
        "! Country code - BT-40, BT-55, BT-69, BT-80
        country     TYPE string,
      END OF ty_s_address.

    TYPES:
      "! A contact - BG-6 (seller), BG-9 (buyer)
      BEGIN OF ty_s_contact,
        "! Contact point - BT-41, BT-56
        name  TYPE string,
        "! Telephone number - BT-42, BT-57
        phone TYPE string,
        "! E-mail address - BT-43, BT-58
        email TYPE string,
      END OF ty_s_contact.

    TYPES:
      "! A party - BG-4 seller, BG-7 buyer, BG-10 payee, BG-11 seller tax representative
      BEGIN OF ty_s_party,
        "! Name - BT-27, BT-44, BT-59, BT-62
        name               TYPE string,
        "! Trading name - BT-28, BT-45
        trading_name       TYPE string,
        "! Identifiers with their schemes - BT-29 / BT-29-1 (several), BT-46 / BT-46-1,
        "! BT-60 / BT-60-1
        t_id               TYPE ty_t_id,
        "! Legal registration identifier and its scheme - BT-30 / BT-30-1,
        "! BT-47 / BT-47-1, BT-61 / BT-61-1
        legal_id           TYPE ty_s_id,
        "! VAT identifier - BT-31, BT-48, BT-63
        vat_id             TYPE string,
        "! Tax registration identifier - BT-32
        tax_id             TYPE string,
        "! Additional legal information - BT-33
        legal_info         TYPE string,
        "! Electronic address and its scheme - BT-34 / BT-34-1, BT-49 / BT-49-1
        electronic_address TYPE ty_s_id,
        "! Postal address - BG-5, BG-8, BG-12
        address            TYPE ty_s_address,
        "! Contact - BG-6, BG-9
        contact            TYPE ty_s_contact,
      END OF ty_s_party.

    TYPES:
      "! An invoice note - BG-1
      BEGIN OF ty_s_note,
        "! Invoice note subject code - BT-21
        subject_code TYPE string,
        "! Invoice note - BT-22
        text         TYPE string,
      END OF ty_s_note.
    "! The invoice notes - BG-1
    TYPES ty_t_note TYPE STANDARD TABLE OF ty_s_note WITH EMPTY KEY.

    TYPES:
      "! A preceding invoice reference - BG-3
      BEGIN OF ty_s_preceding,
        "! Preceding invoice reference - BT-25
        number     TYPE string,
        "! Preceding invoice issue date - BT-26
        issue_date TYPE d,
      END OF ty_s_preceding.
    "! The preceding invoice references - BG-3
    TYPES ty_t_preceding TYPE STANDARD TABLE OF ty_s_preceding WITH EMPTY KEY.

    TYPES:
      "! Delivery information - BG-13
      BEGIN OF ty_s_delivery,
        "! Deliver to party name - BT-70
        party_name  TYPE string,
        "! Deliver to location identifier and its scheme - BT-71 / BT-71-1
        location_id TYPE ty_s_id,
        "! Actual delivery date - BT-72
        date        TYPE d,
        "! Deliver to address - BG-15
        address     TYPE ty_s_address,
      END OF ty_s_delivery.

    TYPES:
      "! A credit transfer - BG-17
      BEGIN OF ty_s_account,
        "! Payment account identifier (IBAN) - BT-84
        id          TYPE string,
        "! Payment account name - BT-85
        name        TYPE string,
        "! Payment service provider identifier (BIC) - BT-86
        provider_id TYPE string,
      END OF ty_s_account.
    "! The credit transfers - BG-17
    TYPES ty_t_account TYPE STANDARD TABLE OF ty_s_account WITH EMPTY KEY.

    TYPES:
      "! Payment card information - BG-18
      BEGIN OF ty_s_card,
        "! Payment card primary account number - BT-87
        number TYPE string,
        "! Payment card holder name - BT-88
        holder TYPE string,
      END OF ty_s_card.

    TYPES:
      "! Direct debit - BG-19
      BEGIN OF ty_s_mandate,
        "! Mandate reference identifier - BT-89
        id              TYPE string,
        "! Bank assigned creditor identifier - BT-90
        creditor_id     TYPE string,
        "! Debited account identifier - BT-91
        debited_account TYPE string,
      END OF ty_s_mandate.

    TYPES:
      "! Payment instructions - BG-16, and the payment terms
      BEGIN OF ty_s_payment,
        "! Payment means type code - BT-81
        means_code TYPE string,
        "! Payment means text - BT-82
        means_text TYPE string,
        "! Remittance information - BT-83
        remittance TYPE string,
        "! Credit transfers - BG-17
        t_account  TYPE ty_t_account,
        "! Payment card information - BG-18
        card       TYPE ty_s_card,
        "! Direct debit - BG-19
        mandate    TYPE ty_s_mandate,
        "! Payment terms - BT-20
        terms      TYPE string,
      END OF ty_s_payment.

    TYPES:
      "! An allowance or a charge on document level - BG-20 (allowance), BG-21 (charge)
      BEGIN OF ty_s_allowance_charge,
        "! abap_true: a charge (BG-21), abap_false: an allowance (BG-20)
        charge       TYPE abap_bool,
        "! Amount - BT-92, BT-99
        amount       TYPE ty_amount,
        "! Base amount - BT-93, BT-100
        base_amount  TYPE ty_amount,
        "! Percentage - BT-94, BT-101
        percent      TYPE ty_percent,
        "! VAT category code - BT-95, BT-102
        vat_category TYPE string,
        "! VAT rate - BT-96, BT-103
        vat_rate     TYPE ty_percent,
        "! Reason - BT-97, BT-104
        reason       TYPE string,
        "! Reason code - BT-98, BT-105
        reason_code  TYPE string,
      END OF ty_s_allowance_charge.
    "! The allowances and charges on document level - BG-20, BG-21
    TYPES ty_t_allowance_charge TYPE STANDARD TABLE OF ty_s_allowance_charge WITH EMPTY KEY.

    TYPES:
      "! An allowance or a charge of a line - BG-27 (allowance), BG-28 (charge)
      BEGIN OF ty_s_line_allowance_charge,
        "! abap_true: a charge (BG-28), abap_false: an allowance (BG-27)
        charge      TYPE abap_bool,
        "! Amount - BT-136, BT-141
        amount      TYPE ty_amount,
        "! Base amount - BT-137, BT-142
        base_amount TYPE ty_amount,
        "! Percentage - BT-138, BT-143
        percent     TYPE ty_percent,
        "! Reason - BT-139, BT-144
        reason      TYPE string,
        "! Reason code - BT-140, BT-145
        reason_code TYPE string,
      END OF ty_s_line_allowance_charge.
    "! The allowances and charges of a line - BG-27, BG-28
    TYPES ty_t_line_allowance_charge TYPE STANDARD TABLE OF ty_s_line_allowance_charge WITH EMPTY KEY.

    TYPES:
      "! The document totals - BG-22
      BEGIN OF ty_s_totals,
        "! Sum of invoice line net amounts - BT-106
        line_total             TYPE ty_amount,
        "! Sum of allowances on document level - BT-107
        allowance_total        TYPE ty_amount,
        "! Sum of charges on document level - BT-108
        charge_total           TYPE ty_amount,
        "! Invoice total amount without VAT - BT-109
        net_total              TYPE ty_amount,
        "! Invoice total VAT amount - BT-110
        vat_total              TYPE ty_amount,
        "! Invoice total VAT amount in the VAT accounting currency - BT-111
        vat_total_tax_currency TYPE ty_amount,
        "! Invoice total amount with VAT - BT-112
        gross_total            TYPE ty_amount,
        "! Paid amount - BT-113
        paid                   TYPE ty_amount,
        "! Rounding amount - BT-114
        rounding               TYPE ty_amount,
        "! Amount due for payment - BT-115
        due                    TYPE ty_amount,
      END OF ty_s_totals.

    TYPES:
      "! A VAT breakdown - BG-23
      BEGIN OF ty_s_vat,
        "! VAT category taxable amount - BT-116
        taxable_amount   TYPE ty_amount,
        "! VAT category tax amount - BT-117
        tax_amount       TYPE ty_amount,
        "! VAT category code - BT-118
        category         TYPE string,
        "! VAT category rate - BT-119
        rate             TYPE ty_percent,
        "! VAT exemption reason text - BT-120
        exemption_reason TYPE string,
        "! VAT exemption reason code - BT-121
        exemption_code   TYPE string,
      END OF ty_s_vat.
    "! The VAT breakdown - BG-23
    TYPES ty_t_vat TYPE STANDARD TABLE OF ty_s_vat WITH EMPTY KEY.

    TYPES:
      "! An additional supporting document - BG-24
      BEGIN OF ty_s_attachment,
        "! Supporting document reference - BT-122
        id          TYPE string,
        "! Supporting document description - BT-123
        description TYPE string,
        "! External document location - BT-124
        uri         TYPE string,
        "! Attached document - BT-125
        content     TYPE xstring,
        "! Attached document MIME code - BT-125-1
        mime_code   TYPE string,
        "! Attached document filename - BT-125-2
        filename    TYPE string,
      END OF ty_s_attachment.
    "! The additional supporting documents - BG-24
    TYPES ty_t_attachment TYPE STANDARD TABLE OF ty_s_attachment WITH EMPTY KEY.

    TYPES:
      "! An item classification identifier - BT-158
      BEGIN OF ty_s_classification,
        "! Item classification identifier - BT-158
        id      TYPE string,
        "! Its scheme identifier - BT-158-1
        scheme  TYPE string,
        "! Its scheme version identifier - BT-158-2
        version TYPE string,
      END OF ty_s_classification.
    "! The item classification identifiers - BT-158
    TYPES ty_t_classification TYPE STANDARD TABLE OF ty_s_classification WITH EMPTY KEY.

    TYPES:
      "! An item attribute - BG-32
      BEGIN OF ty_s_attribute,
        "! Item attribute name - BT-160
        name  TYPE string,
        "! Item attribute value - BT-161
        value TYPE string,
      END OF ty_s_attribute.
    "! The item attributes - BG-32
    TYPES ty_t_attribute TYPE STANDARD TABLE OF ty_s_attribute WITH EMPTY KEY.

    TYPES:
      "! An invoice line - BG-25, with its period (BG-26), allowances and charges
      "! (BG-27, BG-28), price details (BG-29), VAT information (BG-30) and item
      "! information (BG-31, BG-32)
      BEGIN OF ty_s_line,
        "! Invoice line identifier - BT-126
        id                  TYPE string,
        "! Invoice line note - BT-127
        note                TYPE string,
        "! Invoice line object identifier and its scheme - BT-128 / BT-128-1
        object_id           TYPE ty_s_id,
        "! Invoiced quantity - BT-129
        quantity            TYPE ty_quantity,
        "! Invoiced quantity unit of measure code - BT-130
        unit                TYPE string,
        "! Invoice line net amount - BT-131
        net_amount          TYPE ty_amount,
        "! Referenced purchase order line reference - BT-132
        order_line_ref      TYPE string,
        "! Invoice line buyer accounting reference - BT-133
        accounting_ref      TYPE string,
        "! Invoice line period start date - BT-134 (BG-26)
        period_start        TYPE d,
        "! Invoice line period end date - BT-135 (BG-26)
        period_end          TYPE d,
        "! Allowances and charges of the line - BG-27, BG-28
        t_allowance_charge  TYPE ty_t_line_allowance_charge,
        "! Item net price - BT-146 (BG-29)
        net_price           TYPE ty_price,
        "! Item price discount - BT-147 (BG-29)
        price_discount      TYPE ty_price,
        "! Item gross price - BT-148 (BG-29)
        gross_price         TYPE ty_price,
        "! Item price base quantity - BT-149 (BG-29)
        price_base_quantity TYPE ty_quantity,
        "! Item price base quantity unit of measure code - BT-150 (BG-29)
        price_base_unit     TYPE string,
        "! Invoiced item VAT category code - BT-151 (BG-30)
        vat_category        TYPE string,
        "! Invoiced item VAT rate - BT-152 (BG-30)
        vat_rate            TYPE ty_percent,
        "! Item name - BT-153 (BG-31)
        name                TYPE string,
        "! Item description - BT-154 (BG-31)
        description         TYPE string,
        "! Item seller's identifier - BT-155 (BG-31)
        seller_item_id      TYPE string,
        "! Item buyer's identifier - BT-156 (BG-31)
        buyer_item_id       TYPE string,
        "! Item standard identifier and its scheme - BT-157 / BT-157-1 (BG-31)
        standard_id         TYPE ty_s_id,
        "! Item classification identifiers - BT-158 (BG-31)
        t_classification    TYPE ty_t_classification,
        "! Item country of origin - BT-159 (BG-31)
        origin_country      TYPE string,
        "! Item attributes - BG-32
        t_attribute         TYPE ty_t_attribute,
      END OF ty_s_line.
    "! The invoice lines - BG-25
    TYPES ty_t_line TYPE STANDARD TABLE OF ty_s_line WITH EMPTY KEY.

    TYPES:
      "! The invoice - the core model of EN 16931
      BEGIN OF ty_s_invoice,
        "! Invoice number - BT-1
        number               TYPE string,
        "! Invoice issue date - BT-2
        issue_date           TYPE d,
        "! Invoice type code - BT-3
        type_code            TYPE string,
        "! Invoice currency code - BT-5
        currency             TYPE string,
        "! VAT accounting currency code - BT-6
        tax_currency         TYPE string,
        "! Value added tax point date - BT-7
        tax_point_date       TYPE d,
        "! Value added tax point date code - BT-8
        tax_point_code       TYPE string,
        "! Payment due date - BT-9
        due_date             TYPE d,
        "! Buyer reference - BT-10
        buyer_reference      TYPE string,
        "! Project reference - BT-11
        project_ref          TYPE string,
        "! Contract reference - BT-12
        contract_ref         TYPE string,
        "! Purchase order reference - BT-13
        order_ref            TYPE string,
        "! Sales order reference - BT-14
        sales_order_ref      TYPE string,
        "! Receiving advice reference - BT-15
        receiving_advice_ref TYPE string,
        "! Despatch advice reference - BT-16
        despatch_advice_ref  TYPE string,
        "! Tender or lot reference - BT-17
        tender_ref           TYPE string,
        "! Invoiced object identifier and its scheme - BT-18 / BT-18-1
        object_id            TYPE ty_s_id,
        "! Buyer accounting reference - BT-19
        accounting_ref       TYPE string,
        "! Invoice notes - BG-1
        t_note               TYPE ty_t_note,
        "! Business process type - BT-23 (BG-2)
        business_process     TYPE string,
        "! Specification identifier - BT-24 (BG-2); write( ) takes it from the profile
        specification_id     TYPE string,
        "! Preceding invoice references - BG-3
        t_preceding          TYPE ty_t_preceding,
        "! Seller - BG-4
        seller               TYPE ty_s_party,
        "! Buyer - BG-7
        buyer                TYPE ty_s_party,
        "! Payee - BG-10
        payee                TYPE ty_s_party,
        "! Seller tax representative - BG-11
        tax_representative   TYPE ty_s_party,
        "! Delivery information - BG-13
        delivery             TYPE ty_s_delivery,
        "! Invoicing period start date - BT-73 (BG-14)
        period_start         TYPE d,
        "! Invoicing period end date - BT-74 (BG-14)
        period_end           TYPE d,
        "! Payment instructions - BG-16, and the payment terms - BT-20
        payment              TYPE ty_s_payment,
        "! Allowances and charges on document level - BG-20, BG-21
        t_allowance_charge   TYPE ty_t_allowance_charge,
        "! Document totals - BG-22
        totals               TYPE ty_s_totals,
        "! VAT breakdown - BG-23
        t_vat                TYPE ty_t_vat,
        "! Additional supporting documents - BG-24
        t_attachment         TYPE ty_t_attachment,
        "! Invoice lines - BG-25
        t_line               TYPE ty_t_line,
      END OF ty_s_invoice.

    CONSTANTS:
      "! The severities of a finding
      BEGIN OF severity,
        "! The invoice breaks the rule: it is not valid
        error   TYPE string VALUE `ERROR`,
        "! The invoice is valid, but the rule advises against what it holds
        warning TYPE string VALUE `WARNING`,
      END OF severity.

    TYPES:
      "! A finding of validate( ): a rule the invoice breaks
      BEGIN OF ty_s_finding,
        "! The identifier of the rule (BR-01, BR-CO-10, BR-DE-1)
        rule     TYPE string,
        "! severity-error or severity-warning
        severity TYPE string,
        "! The business term or group the finding is about (BT-1, BG-4)
        term     TYPE string,
        "! The path of the field in ty_s_invoice (SELLER-NAME, T_LINE[2]-UNIT)
        path     TYPE string,
        "! What is wrong, in the words of this repository
        text     TYPE string,
      END OF ty_s_finding.
    "! The findings of validate( )
    TYPES ty_t_finding TYPE STANDARD TABLE OF ty_s_finding WITH EMPTY KEY.

    "! Compare two invoices by business line ID. Local checks, not profile rule identifiers.
    "! The texts of the findings are English.
    CLASS-METHODS compare
      IMPORTING
        expected              TYPE ty_s_invoice
        actual                TYPE ty_s_invoice
      RETURNING VALUE(result) TYPE ty_t_finding.

    "! The invoice as XML
    "! @parameter invoice | the invoice
    "! @parameter syntax  | syntaxes-cii or syntaxes-ubl
    "! @parameter profile | a constant of profiles; MINIMUM, BASIC WL, BASIC and EXTENDED in CII only.
    "!                      MINIMUM, BASIC WL and BASIC leave out what they have no place for -
    "!                      left_out( ) of zabapdoc_cl_adoc_einv_cii lists it
    "! @parameter result  | the XML, UTF-8
    "! @raising zabapdoc_cx_adoc_einv_error | the syntax, the profile or the document type is not supported
    CLASS-METHODS write
      IMPORTING
        invoice       TYPE ty_s_invoice
        syntax        TYPE clike DEFAULT `CII`
        profile       TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    "! The amounts of an invoice from its quantities, prices, allowances and charges:
    "! the line net amounts (BT-131), the VAT breakdown (BG-23) and the document totals
    "! (BT-106 to BT-110, BT-112, BT-115). Every amount is rounded to 2 decimals, half
    "! away from zero. A line takes its net price (BT-146) from the gross price less the
    "! discount when it has none; an allowance or a charge with a base amount and a
    "! percentage but no amount gets base amount times percentage. The VAT breakdown has
    "! one row per VAT category and rate of the lines, allowances and charges, in the
    "! order they come first; an exemption reason of a row the invoice had for that
    "! category and rate stays. Kept as they are: the paid amount (BT-113), the rounding
    "! amount (BT-114) and the VAT total in the VAT accounting currency (BT-111).
    "! @parameter invoice | the invoice
    "! @parameter result  | the invoice with its amounts
    CLASS-METHODS calculate
      IMPORTING
        invoice       TYPE ty_s_invoice
      RETURNING
        VALUE(result) TYPE ty_s_invoice.

    "! The invoice of an XML document; the syntax is told by the root element:
    "! CrossIndustryInvoice is CII, Invoice or CreditNote is UBL
    "! @parameter xml    | the XML
    "! @parameter result | the invoice; skipped( ) of zabapdoc_cl_adoc_einv_cii or _ubl lists what the model has no place for
    "! @raising zabapdoc_cx_adoc_einv_error | the XML is not well-formed or of another root
    CLASS-METHODS read
      IMPORTING
        xml           TYPE xstring
      RETURNING
        VALUE(result) TYPE ty_s_invoice.

    "! What is wrong with an e-invoice: the XML is read (CII or UBL), then the rules the
    "! profile asks for are checked - see validate_invoice( ), but nothing is filled: a
    "! document without a specification identifier (BT-24) breaks BR-01. With the findings of
    "! reading: an amount with more than 2 decimals (BR-DEC), a number that is missing (BR-12
    "! to BR-48), a value that is no number or no date (XML-SCHEMA, CII-DT-097), a document
    "! type under the wrong root of UBL (BR-CL-01). Without a profile it is the
    "! one the specification identifier (BT-24) of the document names; EN 16931 for any
    "! identifier this repository does not write.
    "! @parameter xml     | the XML
    "! @parameter profile | a constant of profiles; empty: as BT-24 says
    "! @parameter result  | the findings, errors and warnings; empty when the invoice breaks no rule
    "! @raising zabapdoc_cx_adoc_einv_error | the XML cannot be read, or the profile is not supported
    CLASS-METHODS validate
      IMPORTING
        xml           TYPE xstring
        profile       TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_finding.

    "! What is wrong with an invoice as data: the rules the profile asks for. An empty
    "! specification identifier (BT-24) is taken as the one of the profile, as write( )
    "! writes it - and then, for XRECHNUNG, an empty business process (BT-23) as well.
    "! EN 16931: the rules of EN 16931. XRECHNUNG: those and the rules of XRechnung;
    "! BR-CL-21 and BR-CL-23 are warnings, as the validator configuration of XRechnung
    "! grades them. BASIC and EXTENDED: the rules of EN 16931. MINIMUM and
    "! BASIC WL are no invoices in the sense of EN 16931, its rules are not checked.
    "! MINIMUM, BASIC WL and BASIC: a warning NOT-IN-PROFILE for each filled field the
    "! profile has no place for - write( ) leaves it out; the text names its XML path.
    "! @parameter invoice | the invoice
    "! @parameter profile | a constant of profiles
    "! @parameter result  | the findings, errors and warnings
    "! @raising zabapdoc_cx_adoc_einv_error | the profile is not supported
    CLASS-METHODS validate_invoice
      IMPORTING
        invoice       TYPE ty_s_invoice
        profile       TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_finding.

  PRIVATE SECTION.

    "! The rules the profile asks for, on the invoice as it is - nothing is filled
    "! @parameter invoice | the invoice
    "! @parameter profile | a constant of profiles, in upper case
    "! @parameter result  | the findings, errors and warnings
    "! @raising zabapdoc_cx_adoc_einv_error | the profile is not supported
    CLASS-METHODS check
      IMPORTING
        invoice       TYPE ty_s_invoice
        profile       TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_finding.

    "! The local name of the root element of a document
    CLASS-METHODS root
      IMPORTING
        xml           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    "! The categories whose tax amount is zero whatever the rate
    CLASS-METHODS is_zero_category
      IMPORTING
        category      TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.


CLASS zabapdoc_cl_adoc_einv IMPLEMENTATION.

  METHOD calculate.

    TYPES ty_exact TYPE p LENGTH 16 DECIMALS 10.

    result = invoice.

    " the lines
    LOOP AT result-t_line REFERENCE INTO DATA(lr_line).
      IF lr_line->net_price IS INITIAL AND lr_line->gross_price IS NOT INITIAL.
        lr_line->net_price = lr_line->gross_price - lr_line->price_discount.
      ENDIF.
      DATA(lv_base_quantity) = COND ty_quantity( WHEN lr_line->price_base_quantity IS INITIAL
                                                 THEN 1
                                                 ELSE lr_line->price_base_quantity ).
      " rounded once, to the amount: the product has up to 12 decimals
      DATA(lv_net) = CONV ty_amount( lr_line->quantity * lr_line->net_price / lv_base_quantity ).
      LOOP AT lr_line->t_allowance_charge REFERENCE INTO DATA(lr_line_charge).
        IF     lr_line_charge->amount IS INITIAL
           AND lr_line_charge->base_amount IS NOT INITIAL
           AND lr_line_charge->percent IS NOT INITIAL.
          lr_line_charge->amount = CONV ty_exact( lr_line_charge->base_amount * lr_line_charge->percent / 100 ).
        ENDIF.
        lv_net = COND #( WHEN lr_line_charge->charge = abap_true
                         THEN lv_net + lr_line_charge->amount
                         ELSE lv_net - lr_line_charge->amount ).
      ENDLOOP.
      lr_line->net_amount = lv_net.
    ENDLOOP.

    " the allowances and charges of the document
    LOOP AT result-t_allowance_charge REFERENCE INTO DATA(lr_charge).
      IF     lr_charge->amount IS INITIAL
         AND lr_charge->base_amount IS NOT INITIAL
         AND lr_charge->percent IS NOT INITIAL.
        lr_charge->amount = CONV ty_exact( lr_charge->base_amount * lr_charge->percent / 100 ).
      ENDIF.
    ENDLOOP.

    " the VAT breakdown: one row per category and rate
    DATA(lt_vat) = VALUE ty_t_vat( ).
    LOOP AT result-t_line INTO DATA(ls_line).
      IF NOT line_exists( lt_vat[ category = ls_line-vat_category rate = ls_line-vat_rate ] ).
        INSERT VALUE #( category = ls_line-vat_category rate = ls_line-vat_rate ) INTO TABLE lt_vat.
      ENDIF.
      DATA(lr_vat) = REF #( lt_vat[ category = ls_line-vat_category rate = ls_line-vat_rate ] ).
      lr_vat->taxable_amount = lr_vat->taxable_amount + ls_line-net_amount.
    ENDLOOP.
    LOOP AT result-t_allowance_charge INTO DATA(ls_charge).
      IF NOT line_exists( lt_vat[ category = ls_charge-vat_category rate = ls_charge-vat_rate ] ).
        INSERT VALUE #( category = ls_charge-vat_category rate = ls_charge-vat_rate ) INTO TABLE lt_vat.
      ENDIF.
      lr_vat = REF #( lt_vat[ category = ls_charge-vat_category rate = ls_charge-vat_rate ] ).
      lr_vat->taxable_amount = COND #( WHEN ls_charge-charge = abap_true
                                       THEN lr_vat->taxable_amount + ls_charge-amount
                                       ELSE lr_vat->taxable_amount - ls_charge-amount ).
    ENDLOOP.
    LOOP AT lt_vat REFERENCE INTO lr_vat.
      lr_vat->tax_amount = COND #( WHEN is_zero_category( lr_vat->category ) = abap_false
                                   THEN CONV ty_exact( lr_vat->taxable_amount * lr_vat->rate / 100 ) ).
      IF line_exists( invoice-t_vat[ category = lr_vat->category rate = lr_vat->rate ] ).
        DATA(ls_old) = invoice-t_vat[ category = lr_vat->category rate = lr_vat->rate ].
        lr_vat->exemption_reason = ls_old-exemption_reason.
        lr_vat->exemption_code   = ls_old-exemption_code.
      ENDIF.
    ENDLOOP.
    result-t_vat = lt_vat.

    " the totals
    result-totals-line_total = REDUCE ty_amount( INIT sum = CONV ty_amount( 0 )
                                                 FOR line IN result-t_line
                                                 NEXT sum = sum + line-net_amount ).
    result-totals-allowance_total = REDUCE ty_amount( INIT sum = CONV ty_amount( 0 )
                                                      FOR charge IN result-t_allowance_charge
                                                      WHERE ( charge = abap_false )
                                                      NEXT sum = sum + charge-amount ).
    result-totals-charge_total = REDUCE ty_amount( INIT sum = CONV ty_amount( 0 )
                                                   FOR charge IN result-t_allowance_charge
                                                   WHERE ( charge = abap_true )
                                                   NEXT sum = sum + charge-amount ).
    result-totals-net_total = result-totals-line_total - result-totals-allowance_total
                            + result-totals-charge_total.
    result-totals-vat_total = REDUCE ty_amount( INIT sum = CONV ty_amount( 0 )
                                                FOR vat IN result-t_vat
                                                NEXT sum = sum + vat-tax_amount ).
    result-totals-gross_total = result-totals-net_total + result-totals-vat_total.
    result-totals-due = result-totals-gross_total - result-totals-paid + result-totals-rounding.

  ENDMETHOD.

  METHOD read.

    DATA(lv_root) = root( xml ).
    CASE lv_root.
      WHEN `CrossIndustryInvoice`.
        result = zabapdoc_cl_adoc_einv_cii=>read( xml ).
      WHEN `Invoice` OR `CreditNote`.
        result = zabapdoc_cl_adoc_einv_ubl=>read( xml ).
      WHEN OTHERS.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
          EXPORTING
            val = |The root { lv_root } is neither CII nor UBL|.
    ENDCASE.

  ENDMETHOD.

  METHOD validate.

    DATA(lv_root) = root( xml ).
    DATA(ls_invoice) = read( xml ).
    result = COND #( WHEN lv_root = `CrossIndustryInvoice` THEN zabapdoc_cl_adoc_einv_cii=>findings( )
                     ELSE zabapdoc_cl_adoc_einv_ubl=>findings( ) ).

    DATA(lv_profile) = CONV string( profile ).
    IF lv_profile IS INITIAL.
      lv_profile = SWITCH #( ls_invoice-specification_id
                             WHEN zabapdoc_cl_adoc_einv_cii=>guideline-minimum  THEN profiles-minimum
                             WHEN zabapdoc_cl_adoc_einv_cii=>guideline-basic_wl THEN profiles-basic_wl
                             WHEN zabapdoc_cl_adoc_einv_cii=>guideline-basic    THEN profiles-basic
                             WHEN zabapdoc_cl_adoc_einv_cii=>guideline-extended THEN profiles-extended
                             ELSE COND #( WHEN ls_invoice-specification_id CS `xrechnung`
                                          THEN profiles-xrechnung
                                          ELSE profiles-en16931 ) ).
    ENDIF.
    " no invoice in the sense of EN 16931: a number the profile has no place for is not missing
    IF to_upper( lv_profile ) = profiles-minimum OR to_upper( lv_profile ) = profiles-basic_wl.
      DELETE result WHERE rule CP `BR-++`.
    ENDIF.
    " UBL: the VAT total in the invoice currency is that in the same VAT accounting currency
    " too (BR-53); the rule of CII asks for two different currencies
    IF     lv_root <> `CrossIndustryInvoice` AND ls_invoice-tax_currency IS NOT INITIAL
       AND ls_invoice-tax_currency = ls_invoice-currency.
      ls_invoice-totals-vat_total_tax_currency = ls_invoice-totals-vat_total.
    ENDIF.
    " not validate_invoice( ): it fills an empty BT-24, which this file does not have (BR-01)
    DATA(lt_finding) = check( invoice = ls_invoice
                              profile = to_upper( lv_profile ) ).
    " the reference rejects a payment card number that is too long in CII and warns in UBL
    IF lv_root = `CrossIndustryInvoice`.
      LOOP AT lt_finding REFERENCE INTO DATA(lr_finding) WHERE rule = `BR-51`.
        lr_finding->severity = severity-error.
      ENDLOOP.
    ENDIF.
    INSERT LINES OF lt_finding INTO TABLE result.

  ENDMETHOD.

  METHOD validate_invoice.

    DATA(lv_profile) = to_upper( profile ).
    DATA(ls_invoice) = invoice.
    " data not written yet: BT-24, and for XRECHNUNG BT-23, as write( ) fills them
    IF ls_invoice-specification_id IS INITIAL.
      ls_invoice-specification_id = zabapdoc_cl_adoc_einv_cii=>guideline_id( lv_profile ).
      IF ls_invoice-business_process IS INITIAL AND lv_profile = profiles-xrechnung.
        ls_invoice-business_process = zabapdoc_cl_adoc_einv_cii=>business_process_xrechnung.
      ENDIF.
    ENDIF.

    result = check( invoice = ls_invoice
                    profile = lv_profile ).

  ENDMETHOD.

  METHOD check.

    CASE profile.
      WHEN profiles-en16931.
        result = zabapdoc_cl_adoc_einv_rule=>check( invoice ).
      WHEN profiles-xrechnung.
        result = zabapdoc_cl_adoc_einv_rule=>check( invoice ).
        LOOP AT result REFERENCE INTO DATA(lr_finding) WHERE rule = `BR-CL-21` OR rule = `BR-CL-23`.
          lr_finding->severity = severity-warning.
        ENDLOOP.
        INSERT LINES OF zabapdoc_cl_adoc_einv_rule_de=>check( invoice ) INTO TABLE result.
      WHEN profiles-basic OR profiles-extended.
        result = zabapdoc_cl_adoc_einv_rule=>check( invoice ).
      WHEN profiles-minimum OR profiles-basic_wl.
        " no invoice in the sense of EN 16931 - only what the profile leaves out
      WHEN OTHERS.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
          EXPORTING
            val = |Profile { profile } is not supported|.
    ENDCASE.

    " EN 16931 and XRechnung have a place for everything; their CII holds one preceding invoice
    " (BG-3) only, UBL all of them - and the syntax is not known here
    IF profile = profiles-en16931 OR profile = profiles-xrechnung.
      RETURN.
    ENDIF.

    " BASIC and BASIC WL have no rounding amount (BT-114): the amount due (BT-115) does not follow
    " from the amounts in the file, and the validators reject it
    DATA(lv_due) = CONV ty_amount( invoice-totals-gross_total - invoice-totals-paid ).
    IF     ( profile = profiles-basic OR profile = profiles-basic_wl )
       AND invoice-totals-due <> lv_due
       AND NOT line_exists( result[ rule = `BR-CO-16` ] ).
      INSERT VALUE #( rule     = `BR-CO-16`
                      severity = severity-error
                      term     = `BT-115`
                      path     = `TOTALS-DUE`
                      text     = |The amount due { invoice-totals-due } is not the total with VAT less the paid amount, |
                              && |{ lv_due }; the profile { profile } has no |
                              && |place for a rounding amount (BT-114)| )
             INTO TABLE result.
    ENDIF.

    " a document type write( ) does not write: BR-CL-01 or the type code say it already
    TRY.
        DATA(lt_left_out) = zabapdoc_cl_adoc_einv_cii=>left_out( invoice = invoice
                                                                 profile = profile ).
      CATCH zabapdoc_cx_adoc_einv_error.
        CLEAR lt_left_out.
    ENDTRY.
    LOOP AT lt_left_out INTO DATA(lv_path).
      INSERT VALUE #( rule     = `NOT-IN-PROFILE`
                      severity = severity-warning
                      text     = |{ lv_path } has no place in the profile { profile }, it is left out| )
             INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD root.

    DATA lv_kind TYPE string.

    DATA(lo_reader) = zabapdoc_cl_adoc_einv_context=>xml_reader_create( xml ).
    DO.
      zabapdoc_cl_adoc_einv_context=>xml_reader_next( EXPORTING reader = lo_reader
                                                       IMPORTING kind  = lv_kind
                                                                 name  = result ).
      IF    lv_kind = zabapdoc_cl_adoc_einv_context=>cs_xml_node-open
         OR lv_kind = zabapdoc_cl_adoc_einv_context=>cs_xml_node-end.
        RETURN.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD is_zero_category.

    " exempt, zero rated, reverse charge, intra-community, export, not subject
    result = xsdbool( category = `E` OR category = `Z` OR category = `AE`
                   OR category = `K` OR category = `G` OR category = `O` ).

  ENDMETHOD.

  METHOD write.

    DATA(lv_profile) = to_upper( profile ).
    IF     lv_profile <> profiles-en16931 AND lv_profile <> profiles-xrechnung
       AND lv_profile <> profiles-minimum AND lv_profile <> profiles-basic_wl
       AND lv_profile <> profiles-basic AND lv_profile <> profiles-extended.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
        EXPORTING
          val = |Profile { profile } is not supported|.
    ENDIF.

    CASE to_upper( syntax ).
      WHEN syntaxes-cii.
        result = zabapdoc_cl_adoc_einv_cii=>write( invoice = invoice
                                                   profile = lv_profile ).
      WHEN syntaxes-ubl.
        result = zabapdoc_cl_adoc_einv_ubl=>write( invoice = invoice
                                                   profile = lv_profile ).
      WHEN OTHERS.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
          EXPORTING
            val = |Syntax { syntax } is not supported|.
    ENDCASE.

  ENDMETHOD.


  METHOD compare.

    DATA lt_seen TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
    DATA lt_indexed TYPE SORTED TABLE OF ty_s_line WITH UNIQUE KEY id.

    IF expected-currency <> actual-currency.
      INSERT VALUE #( rule = `CURRENCY` severity = severity-error path = `CURRENCY`
        text = `Invoice currency differs` ) INTO TABLE result.
    ENDIF.
    IF expected-totals-due <> actual-totals-due.
      INSERT VALUE #( rule = `DUE` severity = severity-error path = `TOTALS-DUE`
        text = `Amount due differs` ) INTO TABLE result.
    ENDIF.
    LOOP AT actual-t_line INTO DATA(ls_item).
      INSERT ls_item INTO TABLE lt_indexed.
      IF sy-subrc <> 0 OR ls_item-id IS INITIAL.
        INSERT VALUE #( rule = `ID` severity = severity-error path = ls_item-id
          text = `Missing or repeated line ID` ) INTO TABLE result.
      ENDIF.
    ENDLOOP.
    LOOP AT expected-t_line INTO DATA(ls_source).
      INSERT ls_source-id INTO TABLE lt_seen.
      IF sy-subrc <> 0 OR ls_source-id IS INITIAL.
        INSERT VALUE #( rule = `ID` severity = severity-error path = ls_source-id
          text = `Invalid reference line ID` ) INTO TABLE result.
        CONTINUE.
      ENDIF.
      IF NOT line_exists( lt_indexed[ id = ls_source-id ] ).
        INSERT VALUE #( rule = `MISSING` severity = severity-error path = ls_source-id
          text = `Missing line` ) INTO TABLE result.
        CONTINUE.
      ENDIF.
      ls_item = lt_indexed[ id = ls_source-id ].
      IF ls_source-quantity <> ls_item-quantity OR ls_source-unit <> ls_item-unit.
        INSERT VALUE #( rule = `QTY` severity = severity-error path = ls_source-id
          text = `Quantity or unit differs` ) INTO TABLE result.
      ENDIF.
      IF ls_source-net_amount <> ls_item-net_amount OR ls_source-net_price <> ls_item-net_price.
        INSERT VALUE #( rule = `NET` severity = severity-error path = ls_source-id
          text = `Price or net amount differs` ) INTO TABLE result.
      ENDIF.
      IF ls_source-vat_category <> ls_item-vat_category OR ls_source-vat_rate <> ls_item-vat_rate.
        INSERT VALUE #( rule = `VAT` severity = severity-error path = ls_source-id
          text = `Tax category or rate differs` ) INTO TABLE result.
      ENDIF.
    ENDLOOP.
    LOOP AT lt_indexed INTO ls_item.
      IF NOT line_exists( lt_seen[ table_line = ls_item-id ] ).
        INSERT VALUE #( rule = `EXTRA` severity = severity-error path = ls_item-id
          text = `Unexpected line` ) INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
