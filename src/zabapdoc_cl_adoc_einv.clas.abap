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
    TYPES ty_t_id TYPE STANDARD TABLE OF ty_s_id WITH DEFAULT KEY.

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
    TYPES ty_t_note TYPE STANDARD TABLE OF ty_s_note WITH DEFAULT KEY.

    TYPES:
      "! A preceding invoice reference - BG-3
      BEGIN OF ty_s_preceding,
        "! Preceding invoice reference - BT-25
        number     TYPE string,
        "! Preceding invoice issue date - BT-26
        issue_date TYPE d,
      END OF ty_s_preceding.
    "! The preceding invoice references - BG-3
    TYPES ty_t_preceding TYPE STANDARD TABLE OF ty_s_preceding WITH DEFAULT KEY.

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
    TYPES ty_t_account TYPE STANDARD TABLE OF ty_s_account WITH DEFAULT KEY.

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
    TYPES ty_t_allowance_charge TYPE STANDARD TABLE OF ty_s_allowance_charge WITH DEFAULT KEY.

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
    TYPES ty_t_line_allowance_charge TYPE STANDARD TABLE OF ty_s_line_allowance_charge WITH DEFAULT KEY.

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
    TYPES ty_t_vat TYPE STANDARD TABLE OF ty_s_vat WITH DEFAULT KEY.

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
    TYPES ty_t_attachment TYPE STANDARD TABLE OF ty_s_attachment WITH DEFAULT KEY.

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
    TYPES ty_t_classification TYPE STANDARD TABLE OF ty_s_classification WITH DEFAULT KEY.

    TYPES:
      "! An item attribute - BG-32
      BEGIN OF ty_s_attribute,
        "! Item attribute name - BT-160
        name  TYPE string,
        "! Item attribute value - BT-161
        value TYPE string,
      END OF ty_s_attribute.
    "! The item attributes - BG-32
    TYPES ty_t_attribute TYPE STANDARD TABLE OF ty_s_attribute WITH DEFAULT KEY.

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
    TYPES ty_t_line TYPE STANDARD TABLE OF ty_s_line WITH DEFAULT KEY.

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
    TYPES ty_t_finding TYPE STANDARD TABLE OF ty_s_finding WITH DEFAULT KEY.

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
    DATA temp111 LIKE LINE OF result-t_line.
    DATA lr_line LIKE REF TO temp111.
      DATA temp112 TYPE ty_quantity.
      DATA lv_base_quantity LIKE temp112.
      DATA temp113 TYPE ty_amount.
      DATA lv_net LIKE temp113.
      DATA temp114 LIKE LINE OF lr_line->t_allowance_charge.
      DATA lr_line_charge LIKE REF TO temp114.
          DATA temp115 TYPE ty_exact.
        DATA temp116 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA temp117 LIKE LINE OF result-t_allowance_charge.
    DATA lr_charge LIKE REF TO temp117.
        DATA temp118 TYPE ty_exact.
    DATA temp119 TYPE ty_t_vat.
    DATA lt_vat LIKE temp119.
    DATA ls_line LIKE LINE OF result-t_line.
      DATA temp120 LIKE sy-subrc.
        DATA temp121 TYPE zabapdoc_cl_adoc_einv=>ty_s_vat.
      FIELD-SYMBOLS <temp122> TYPE zabapdoc_cl_adoc_einv=>ty_s_vat.
DATA lr_vat LIKE REF TO <temp122>.
    DATA ls_charge LIKE LINE OF result-t_allowance_charge.
      DATA temp123 LIKE sy-subrc.
        DATA temp124 TYPE zabapdoc_cl_adoc_einv=>ty_s_vat.
      FIELD-SYMBOLS <temp125> TYPE zabapdoc_cl_adoc_einv=>ty_s_vat.
      DATA temp126 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
      DATA temp127 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
        DATA temp45 TYPE ty_exact.
      DATA temp128 LIKE sy-subrc.
        DATA ls_old TYPE zabapdoc_cl_adoc_einv=>ty_s_vat.
        FIELD-SYMBOLS <temp46> LIKE LINE OF invoice-t_vat.
        DATA temp47 LIKE sy-tabix.
    DATA temp48 TYPE ty_amount.
    DATA temp46 TYPE ty_amount.
    DATA temp130 LIKE temp46.
    DATA line LIKE LINE OF result-t_line.
    DATA temp3 TYPE ty_amount.
    DATA temp1 TYPE ty_amount.
    DATA temp50 LIKE temp1.
    DATA temp51 LIKE LINE OF result-t_allowance_charge.
    DATA temp2 TYPE ty_amount.
    DATA temp17 TYPE ty_amount.
    DATA temp5 LIKE temp17.
    DATA charge LIKE LINE OF result-t_allowance_charge.
    DATA temp4 TYPE ty_amount.
    DATA temp18 TYPE ty_amount.
    DATA sum LIKE temp18.
    DATA vat LIKE LINE OF result-t_vat.

    result = invoice.

    " the lines
    LOOP AT result-t_line REFERENCE INTO lr_line.
      IF lr_line->net_price IS INITIAL AND lr_line->gross_price IS NOT INITIAL.
        lr_line->net_price = lr_line->gross_price - lr_line->price_discount.
      ENDIF.
      IF lr_line->price_base_quantity IS INITIAL.
        temp112 = 1.
      ELSE.
        temp112 = lr_line->price_base_quantity.
      ENDIF.
      lv_base_quantity = temp112.
      " rounded once, to the amount: the product has up to 12 decimals
      temp113 = lr_line->quantity * lr_line->net_price / lv_base_quantity.
      lv_net = temp113.
      LOOP AT lr_line->t_allowance_charge REFERENCE INTO lr_line_charge.
        IF     lr_line_charge->amount IS INITIAL
           AND lr_line_charge->base_amount IS NOT INITIAL
           AND lr_line_charge->percent IS NOT INITIAL.
          temp115 = lr_line_charge->base_amount * lr_line_charge->percent / 100.
          lr_line_charge->amount = temp115.
        ENDIF.
        IF lr_line_charge->charge = abap_true.
          temp116 = lv_net + lr_line_charge->amount.
        ELSE.
          temp116 = lv_net - lr_line_charge->amount.
        ENDIF.
        lv_net = temp116.
      ENDLOOP.
      lr_line->net_amount = lv_net.
    ENDLOOP.

    " the allowances and charges of the document
    LOOP AT result-t_allowance_charge REFERENCE INTO lr_charge.
      IF     lr_charge->amount IS INITIAL
         AND lr_charge->base_amount IS NOT INITIAL
         AND lr_charge->percent IS NOT INITIAL.
        temp118 = lr_charge->base_amount * lr_charge->percent / 100.
        lr_charge->amount = temp118.
      ENDIF.
    ENDLOOP.

    " the VAT breakdown: one row per category and rate
    CLEAR temp119.
    lt_vat = temp119.
    LOOP AT result-t_line INTO ls_line.
      READ TABLE lt_vat WITH KEY category = ls_line-vat_category rate = ls_line-vat_rate TRANSPORTING NO FIELDS.
      temp120 = sy-subrc.
      IF NOT temp120 = 0.
        CLEAR temp121.
        temp121-category = ls_line-vat_category.
        temp121-rate = ls_line-vat_rate.
        INSERT temp121 INTO TABLE lt_vat.
      ENDIF.
      READ TABLE lt_vat WITH KEY category = ls_line-vat_category rate = ls_line-vat_rate ASSIGNING <temp122>.
IF sy-subrc <> 0.
  ASSERT 1 = 0.
ENDIF.
GET REFERENCE OF <temp122> INTO lr_vat.
      lr_vat->taxable_amount = lr_vat->taxable_amount + ls_line-net_amount.
    ENDLOOP.
    LOOP AT result-t_allowance_charge INTO ls_charge.
      READ TABLE lt_vat WITH KEY category = ls_charge-vat_category rate = ls_charge-vat_rate TRANSPORTING NO FIELDS.
      temp123 = sy-subrc.
      IF NOT temp123 = 0.
        CLEAR temp124.
        temp124-category = ls_charge-vat_category.
        temp124-rate = ls_charge-vat_rate.
        INSERT temp124 INTO TABLE lt_vat.
      ENDIF.
      READ TABLE lt_vat WITH KEY category = ls_charge-vat_category rate = ls_charge-vat_rate ASSIGNING <temp125>.
IF sy-subrc <> 0.
  ASSERT 1 = 0.
ENDIF.
GET REFERENCE OF <temp125> INTO lr_vat.
      IF ls_charge-charge = abap_true.
        temp126 = lr_vat->taxable_amount + ls_charge-amount.
      ELSE.
        temp126 = lr_vat->taxable_amount - ls_charge-amount.
      ENDIF.
      lr_vat->taxable_amount = temp126.
    ENDLOOP.
    LOOP AT lt_vat REFERENCE INTO lr_vat.
      IF is_zero_category( lr_vat->category ) = abap_false.
        temp45 = lr_vat->taxable_amount * lr_vat->rate / 100.
        temp127 = temp45.
      ELSE.
        CLEAR temp127.
      ENDIF.
      lr_vat->tax_amount = temp127.
      READ TABLE invoice-t_vat WITH KEY category = lr_vat->category rate = lr_vat->rate TRANSPORTING NO FIELDS.
      temp128 = sy-subrc.
      IF temp128 = 0.
        temp47 = sy-tabix.
        READ TABLE invoice-t_vat WITH KEY category = lr_vat->category rate = lr_vat->rate ASSIGNING <temp46>.
        sy-tabix = temp47.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        ls_old = <temp46>.
        lr_vat->exemption_reason = ls_old-exemption_reason.
        lr_vat->exemption_code   = ls_old-exemption_code.
      ENDIF.
    ENDLOOP.
    result-t_vat = lt_vat.

    " the totals
    temp46 = 0.
    temp130 = temp46.
    LOOP AT result-t_line INTO line.
      temp130 = temp130 + line-net_amount.
    ENDLOOP.
    temp48 = temp130.
    result-totals-line_total = temp48.
    temp1 = 0.
    temp50 = temp1.
    LOOP AT result-t_allowance_charge INTO temp51 WHERE charge = abap_false.
      temp50 = temp50 + temp51-amount.
    ENDLOOP.
    temp3 = temp50.
    result-totals-allowance_total = temp3.
    temp17 = 0.
    temp5 = temp17.
    LOOP AT result-t_allowance_charge INTO charge WHERE charge = abap_true.
      temp5 = temp5 + charge-amount.
    ENDLOOP.
    temp2 = temp5.
    result-totals-charge_total = temp2.
    result-totals-net_total = result-totals-line_total - result-totals-allowance_total
                            + result-totals-charge_total.
    temp18 = 0.
    sum = temp18.
    LOOP AT result-t_vat INTO vat.
      sum = sum + vat-tax_amount.
    ENDLOOP.
    temp4 = sum.
    result-totals-vat_total = temp4.
    result-totals-gross_total = result-totals-net_total + result-totals-vat_total.
    result-totals-due = result-totals-gross_total - result-totals-paid + result-totals-rounding.

  ENDMETHOD.

  METHOD read.

    DATA lv_root TYPE string.
    lv_root = root( xml ).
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

    DATA lv_root TYPE string.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp5 TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp6 TYPE string.
    DATA lv_profile LIKE temp6.
      DATA temp7 TYPE string.
          DATA temp19 TYPE string.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
      DATA temp8 LIKE LINE OF lt_finding.
      DATA lr_finding LIKE REF TO temp8.
    lv_root = root( xml ).
    ls_invoice = read( xml ).
    IF lv_root = `CrossIndustryInvoice`.
      temp5 = zabapdoc_cl_adoc_einv_cii=>findings( ).
    ELSE.
      temp5 = zabapdoc_cl_adoc_einv_ubl=>findings( ).
    ENDIF.
    result = temp5.

    temp6 = profile.
    lv_profile = temp6.
    IF lv_profile IS INITIAL.
      CASE ls_invoice-specification_id.
        WHEN zabapdoc_cl_adoc_einv_cii=>guideline-minimum.
          temp7 = profiles-minimum.
        WHEN zabapdoc_cl_adoc_einv_cii=>guideline-basic_wl.
          temp7 = profiles-basic_wl.
        WHEN zabapdoc_cl_adoc_einv_cii=>guideline-basic.
          temp7 = profiles-basic.
        WHEN zabapdoc_cl_adoc_einv_cii=>guideline-extended.
          temp7 = profiles-extended.
        WHEN OTHERS.
          IF ls_invoice-specification_id CS `xrechnung`.
            temp19 = profiles-xrechnung.
          ELSE.
            temp19 = profiles-en16931.
          ENDIF.
          temp7 = temp19.
      ENDCASE.
      lv_profile = temp7.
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
    lt_finding = check( invoice = ls_invoice
                              profile = to_upper( lv_profile ) ).
    " the reference rejects a payment card number that is too long in CII and warns in UBL
    IF lv_root = `CrossIndustryInvoice`.
      LOOP AT lt_finding REFERENCE INTO lr_finding WHERE rule = `BR-51`.
        lr_finding->severity = severity-error.
      ENDLOOP.
    ENDIF.
    INSERT LINES OF lt_finding INTO TABLE result.

  ENDMETHOD.

  METHOD validate_invoice.

    DATA lv_profile TYPE string.
    DATA ls_invoice LIKE invoice.
    lv_profile = to_upper( profile ).
    ls_invoice = invoice.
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
        DATA temp9 LIKE LINE OF result.
        DATA lr_finding LIKE REF TO temp9.
        DATA lt_left_out TYPE string_table.
    DATA lv_path LIKE LINE OF lt_left_out.
      DATA temp10 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.

    CASE profile.
      WHEN profiles-en16931.
        result = zabapdoc_cl_adoc_einv_rule=>check( invoice ).
      WHEN profiles-xrechnung.
        result = zabapdoc_cl_adoc_einv_rule=>check( invoice ).
        LOOP AT result REFERENCE INTO lr_finding WHERE rule = `BR-CL-21` OR rule = `BR-CL-23`.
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

    " a document type write( ) does not write: BR-CL-01 or the type code say it already
    TRY.
        lt_left_out = zabapdoc_cl_adoc_einv_cii=>left_out( invoice = invoice
                                                                 profile = profile ).
      CATCH zabapdoc_cx_adoc_einv_error.
        CLEAR lt_left_out.
    ENDTRY.
    LOOP AT lt_left_out INTO lv_path.
      CLEAR temp10.
      temp10-rule = `NOT-IN-PROFILE`.
      temp10-severity = severity-warning.
      temp10-text = |{ lv_path } has no place in the profile { profile }, it is left out|.
      INSERT temp10
             INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD root.

    DATA lv_kind TYPE string.

    DATA lo_reader TYPE REF TO object.
    lo_reader = zabapdoc_cl_adoc_einv_context=>xml_reader_create( xml ).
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
    DATA temp1 TYPE xsdboolean.
    temp1 = boolc( category = `E` OR category = `Z` OR category = `AE`
OR category = `K` OR category = `G` OR category = `O` ).
    result = temp1.

  ENDMETHOD.

  METHOD write.

    DATA lv_profile TYPE string.
    DATA temp1 TYPE string.
    lv_profile = to_upper( profile ).
    IF     lv_profile <> profiles-en16931 AND lv_profile <> profiles-xrechnung
       AND lv_profile <> profiles-minimum AND lv_profile <> profiles-basic_wl
       AND lv_profile <> profiles-basic AND lv_profile <> profiles-extended.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
        EXPORTING
          val = |Profile { profile } is not supported|.
    ENDIF.

    temp1 = to_upper( syntax ).
    CASE temp1.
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

    TYPES temp1 TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
DATA lt_seen TYPE temp1.
    TYPES temp2 TYPE SORTED TABLE OF ty_s_line WITH UNIQUE KEY id.
DATA lt_indexed TYPE temp2.
      DATA temp11 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
      DATA temp12 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
    DATA ls_item LIKE LINE OF actual-t_line.
        DATA temp13 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
    DATA ls_source LIKE LINE OF expected-t_line.
        DATA temp14 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
      DATA temp15 LIKE sy-subrc.
      DATA temp16 LIKE sy-subrc.
        DATA temp17 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
      FIELD-SYMBOLS <temp18> LIKE LINE OF lt_indexed.
      DATA temp19 LIKE sy-tabix.
        DATA temp20 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
        DATA temp21 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
        DATA temp22 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
      DATA temp23 LIKE sy-subrc.
        DATA temp24 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.

    IF expected-currency <> actual-currency.
      CLEAR temp11.
      temp11-rule = `CURRENCY`.
      temp11-severity = severity-error.
      temp11-path = `CURRENCY`.
      temp11-text = `Invoice currency differs`.
      INSERT temp11 INTO TABLE result.
    ENDIF.
    IF expected-totals-due <> actual-totals-due.
      CLEAR temp12.
      temp12-rule = `DUE`.
      temp12-severity = severity-error.
      temp12-path = `TOTALS-DUE`.
      temp12-text = `Amount due differs`.
      INSERT temp12 INTO TABLE result.
    ENDIF.
    LOOP AT actual-t_line INTO ls_item.
      INSERT ls_item INTO TABLE lt_indexed.
      IF sy-subrc <> 0 OR ls_item-id IS INITIAL.
        CLEAR temp13.
        temp13-rule = `ID`.
        temp13-severity = severity-error.
        temp13-path = ls_item-id.
        temp13-text = `Missing or repeated line ID`.
        INSERT temp13 INTO TABLE result.
      ENDIF.
    ENDLOOP.
    LOOP AT expected-t_line INTO ls_source.
      INSERT ls_source-id INTO TABLE lt_seen.
      IF sy-subrc <> 0 OR ls_source-id IS INITIAL.
        CLEAR temp14.
        temp14-rule = `ID`.
        temp14-severity = severity-error.
        temp14-path = ls_source-id.
        temp14-text = `Invalid reference line ID`.
        INSERT temp14 INTO TABLE result.
        CONTINUE.
      ENDIF.
      temp16 = sy-subrc.
      READ TABLE lt_indexed WITH KEY id = ls_source-id TRANSPORTING NO FIELDS.
      temp15 = sy-subrc.
      sy-subrc = temp16.
      IF NOT temp15 = 0.
        CLEAR temp17.
        temp17-rule = `MISSING`.
        temp17-severity = severity-error.
        temp17-path = ls_source-id.
        temp17-text = `Missing line`.
        INSERT temp17 INTO TABLE result.
        CONTINUE.
      ENDIF.
      temp19 = sy-tabix.
      READ TABLE lt_indexed WITH KEY id = ls_source-id ASSIGNING <temp18>.
      sy-tabix = temp19.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_item = <temp18>.
      IF ls_source-quantity <> ls_item-quantity OR ls_source-unit <> ls_item-unit.
        CLEAR temp20.
        temp20-rule = `QTY`.
        temp20-severity = severity-error.
        temp20-path = ls_source-id.
        temp20-text = `Quantity or unit differs`.
        INSERT temp20 INTO TABLE result.
      ENDIF.
      IF ls_source-net_amount <> ls_item-net_amount OR ls_source-net_price <> ls_item-net_price.
        CLEAR temp21.
        temp21-rule = `NET`.
        temp21-severity = severity-error.
        temp21-path = ls_source-id.
        temp21-text = `Price or net amount differs`.
        INSERT temp21 INTO TABLE result.
      ENDIF.
      IF ls_source-vat_category <> ls_item-vat_category OR ls_source-vat_rate <> ls_item-vat_rate.
        CLEAR temp22.
        temp22-rule = `VAT`.
        temp22-severity = severity-error.
        temp22-path = ls_source-id.
        temp22-text = `Tax category or rate differs`.
        INSERT temp22 INTO TABLE result.
      ENDIF.
    ENDLOOP.
    LOOP AT lt_indexed INTO ls_item.
      READ TABLE lt_seen WITH KEY table_line = ls_item-id TRANSPORTING NO FIELDS.
      temp23 = sy-subrc.
      IF NOT temp23 = 0.
        CLEAR temp24.
        temp24-rule = `EXTRA`.
        temp24-severity = severity-error.
        temp24-path = ls_item-id.
        temp24-text = `Unexpected line`.
        INSERT temp24 INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
