"! <p class="shorttext synchronized">einvoice - OASIS UBL</p>
"! The invoice of zabapdoc_cl_adoc_einv as OASIS UBL 2.1, the second syntax EN 16931
"! binds: write( ) makes an Invoice or a CreditNote of the model, read( ) the model of
"! either.
CLASS zabapdoc_cl_adoc_einv_ubl DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    CONSTANTS:
      "! The namespaces of a UBL document
      BEGIN OF namespace,
        "! The root of an invoice, the default namespace
        invoice     TYPE string VALUE `urn:oasis:names:specification:ubl:schema:xsd:Invoice-2`,
        "! The root of a credit note, the default namespace
        credit_note TYPE string VALUE `urn:oasis:names:specification:ubl:schema:xsd:CreditNote-2`,
        "! The aggregates, prefix cac
        cac         TYPE string VALUE `urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2`,
        "! The basic components, prefix cbc
        cbc         TYPE string VALUE `urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2`,
      END OF namespace.

    "! The network of a payment card (BG-18): UBL asks for one, the model has none
    CONSTANTS card_network TYPE string VALUE `mapped-from-cii`.

    "! The invoice as UBL XML: an Invoice, or a CreditNote for the type code 381. The
    "! customization identifier (BT-24) is that of the profile, as in CII; the profile
    "! XRECHNUNG writes a business process (BT-23) when the invoice has none. Empty
    "! optional fields write no element; amounts are written with 2 decimals and their
    "! currency, quantities, prices and rates without trailing zeros, dates as YYYY-MM-DD.
    "! @parameter invoice | the invoice; an empty type code is written as 380
    "! @parameter profile | zabapdoc_cl_adoc_einv=&gt;profiles-en16931 or -xrechnung; the profiles of ZUGFeRD do not exist in UBL
    "! @parameter result  | the XML, UTF-8
    "! @raising zabapdoc_cx_adoc_einv_error | the profile or the document type is not supported
    CLASS-METHODS write
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        profile       TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    "! The value of the time code BT-8 in UBL for its value in CII (the model holds the
    "! CII value): 5 - 3, 29 - 35, 72 - 432
    "! @parameter cii    | the code of CII
    "! @parameter result | the code of UBL; the code itself when it is none of the three
    CLASS-METHODS tax_point_code_ubl
      IMPORTING
        cii           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The value of the time code BT-8 in CII for its value in UBL
    "! @parameter ubl    | the code of UBL
    "! @parameter result | the code of CII; the code itself when it is none of the three
    CLASS-METHODS tax_point_code_cii
      IMPORTING
        ubl           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The invoice of a UBL Invoice or CreditNote. The elements are recognized by their
    "! local names: the namespace prefixes may be any. An element the model has no place
    "! for is left out, with everything inside it; skipped( ) lists them.
    "! @parameter xml    | the XML
    "! @parameter result | the invoice
    "! @raising zabapdoc_cx_adoc_einv_error | the XML is not well-formed or its root is neither Invoice nor CreditNote
    CLASS-METHODS read
      IMPORTING
        xml           TYPE xstring
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! What the last read( ) left out: the path of each element the model has no place
    "! for (local names from the root, separated by /), and of each value that could not
    "! be read (a number or a date that is none) with its text behind a blank
    "! @parameter result | the paths, in the order of the document
    CLASS-METHODS skipped
      RETURNING
        VALUE(result) TYPE string_table.

    "! What the last read( ) found that the model cannot hold: an amount written with more
    "! than 2 decimals, or with white space behind it, under its rule BR-DEC-n; a number that is
    "! missing (BR-12 to -15, -22, -24, -26, -31, -36, -41, -43, -45, -46, -48); a text that is no
    "! number or no date (XML-SCHEMA); the document type of a credit
    "! note in an Invoice, or the other way round (BR-CL-01). The path is that of the
    "! element in the XML
    "! @parameter result | the findings, in the order of the document
    CLASS-METHODS findings
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! The document types of a credit note, as BR-CL-01 of UBL lists them (release 1.3.16)
    CONSTANTS c_credit_codes TYPE string VALUE ` 81 83 261 262 296 308 381 396 420 458 502 503 532 `.

    "! The XML written so far
    DATA mv_xml      TYPE string.
    "! The depth of the next element
    DATA mv_depth    TYPE i.
    "! The currency of the amounts
    DATA mv_currency TYPE string.
    "! abap_true: a credit note
    DATA mv_credit   TYPE abap_bool.

    METHODS open
      IMPORTING
        name       TYPE string
        attributes TYPE string OPTIONAL.

    METHODS close
      IMPORTING
        name TYPE string.

    "! An element with a text - nothing when the text is empty
    METHODS leaf
      IMPORTING
        name       TYPE string
        val        TYPE string
        attributes TYPE string OPTIONAL.

    "! An amount element with its currency
    METHODS amount
      IMPORTING
        name     TYPE string
        val      TYPE zabapdoc_cl_adoc_einv=>ty_amount
        currency TYPE string OPTIONAL.

    "! An element with a date as YYYY-MM-DD - nothing when the date is initial
    METHODS date
      IMPORTING
        name TYPE string
        val  TYPE d.

    "! An attribute, with a blank in front - empty when the value is empty
    CLASS-METHODS attribute
      IMPORTING
        name          TYPE string
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! A quantity, a price or a rate without trailing zeros
    CLASS-METHODS decimal
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE string.

    METHODS document
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        profile TYPE string.

    "! The document references: order, preceding invoices, despatch, receipt, contract,
    "! tender, attachments, invoiced object and project, in the order of the schema
    METHODS references
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    METHODS reference
      IMPORTING
        name TYPE string
        id   TYPE string.

    "! The additional document references: attachments, BT-18, for a credit note BT-11
    METHODS additional
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! A party: seller, buyer
    METHODS party
      IMPORTING
        name        TYPE string
        party       TYPE zabapdoc_cl_adoc_einv=>ty_s_party
        creditor_id TYPE string OPTIONAL
        seller      TYPE abap_bool DEFAULT abap_false.

    METHODS identifications
      IMPORTING
        t_id        TYPE zabapdoc_cl_adoc_einv=>ty_t_id
        creditor_id TYPE string OPTIONAL.

    METHODS address
      IMPORTING
        name    TYPE string
        address TYPE zabapdoc_cl_adoc_einv=>ty_s_address.

    METHODS tax_scheme
      IMPORTING
        company_id TYPE string
        scheme     TYPE string.

    "! A tax category: ID, percent (not for O, unless that of the breakdown), exemption, scheme VAT
    METHODS tax_category
      IMPORTING
        name             TYPE string
        category         TYPE string
        rate             TYPE zabapdoc_cl_adoc_einv=>ty_percent
        breakdown        TYPE abap_bool DEFAULT abap_false
        exemption_code   TYPE string OPTIONAL
        exemption_reason TYPE string OPTIONAL.

    METHODS delivery
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    METHODS payment
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    METHODS totals
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    METHODS line
      IMPORTING
        line TYPE zabapdoc_cl_adoc_einv=>ty_s_line.

    "! An allowance or a charge: indicator, reason code, reason, percentage, amount, base
    METHODS allowance_charge
      IMPORTING
        charge      TYPE abap_bool
        reason_code TYPE string
        reason      TYPE string
        percent     TYPE zabapdoc_cl_adoc_einv=>ty_percent
        amount      TYPE zabapdoc_cl_adoc_einv=>ty_amount
        base_amount TYPE zabapdoc_cl_adoc_einv=>ty_amount.

    "! What the last read( ) left out
    CLASS-DATA gt_skipped TYPE string_table.
    "! What the last read( ) found
    CLASS-DATA gt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.

    " ---- reading ----
    DATA ms_invoice     TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    "! The root: Invoice or CreditNote
    DATA mv_root        TYPE string.
    "! The text of the element that is open, its path, the attributes opened last
    DATA mv_text        TYPE string.
    "! The same text with the white space before and behind it
    DATA mv_raw         TYPE string.
    "! The tax scheme of the VAT category just read; empty: it names none
    DATA mv_vat_scheme  TYPE string.
    "! The paths of the numbers read, until the group they are missed in closes
    TYPES temp1_c672f3f96c TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
DATA mt_number      TYPE temp1_c672f3f96c.
    DATA mv_path        TYPE string.
    DATA mt_attribute   TYPE zabapdoc_cl_adoc_einv_context=>ty_t_xml_attribute.
    DATA mr_line        TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_line.
    DATA mr_party       TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_party.
    DATA mr_charge      TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_allowance_charge.
    DATA mr_line_charge TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_line_allowance_charge.
    DATA mr_vat         TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_vat.
    DATA mr_account     TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_account.
    "! abap_true: the party names its trading name in PartyName (seller, buyer)
    DATA mv_trading     TYPE abap_bool.
    "! A tax scheme of a party, taken over by its scheme when it closes
    DATA mv_company_id  TYPE string.
    DATA mv_tax_scheme  TYPE string.
    "! A document reference, dispatched by its type code when it closes
    DATA ms_document    TYPE zabapdoc_cl_adoc_einv=>ty_s_attachment.
    DATA mv_doc_type    TYPE string.
    DATA mv_doc_scheme  TYPE string.

    METHODS parse
      IMPORTING
        xml TYPE xstring.

    "! An element opens (closing = abap_false) or closes; abap_false when the model has
    "! no place for it
    METHODS element
      IMPORTING
        path          TYPE string
        closing       TYPE abap_bool
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS line_element
      IMPORTING
        path          TYPE string
        closing       TYPE abap_bool
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! An element of a party: its identifications, names, address, tax schemes, legal
    "! entity, contact
    METHODS party_element
      IMPORTING
        path          TYPE string
        closing       TYPE abap_bool
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! An element of a postal address into the address given
    METHODS address_element
      IMPORTING
        path          TYPE string
        closing       TYPE abap_bool
        address       TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_address
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS attr
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The text as an amount; a text that is no number is noted in skipped( ), more than
    "! 2 decimals in findings( ) under the rule (BR-DEC-n) and the term given
    METHODS to_amount
      IMPORTING
        rule          TYPE string
        term          TYPE string
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_amount.

    "! A finding about the element that is read; name: about its child of that name
    METHODS found
      IMPORTING
        rule     TYPE string
        severity TYPE string DEFAULT zabapdoc_cl_adoc_einv=>severity-error
        term     TYPE string OPTIONAL
        name     TYPE string OPTIONAL
        text     TYPE string.

    "! Notes the number of the element as read; a finding when its text is no xs:decimal,
    "! as the XML schemas ask for
    METHODS number_read.

    "! A finding when the group that closes has no number under the name (or path) given
    METHODS need
      IMPORTING
        name TYPE string
        rule TYPE string
        term TYPE string
        text TYPE string.

    "! An element has closed: the numbers EN 16931 asks for in it
    METHODS missing_numbers.

    "! Notes what the rules of EN 16931 ask of the XML and the model cannot show:
    "! the tax scheme VAT of a VAT category, a period with a date
    METHODS broken_groups.

    "! Takes over the code of the first payment means; notes another code behind it
    METHODS means_read
      IMPORTING
        code TYPE string.

    "! Takes over the first remittance information; notes another one behind it
    METHODS remittance_read
      IMPORTING
        text TYPE string.

    "! Notes a VAT category whose tax scheme is not VAT: for the rules it is none
    METHODS need_vat
      IMPORTING
        category TYPE csequence
        rule     TYPE string
        term     TYPE string.

    "! The text as a quantity, a price or a rate
    METHODS to_decimal
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_price.

    "! The text as a date YYYY-MM-DD; anything else is noted in skipped( )
    METHODS to_date
      RETURNING
        VALUE(result) TYPE d.

    "! True when eight digits, YYYYMMDD, are a day of the calendar
    CLASS-METHODS is_date
      IMPORTING
        digits        TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The value of an element: without the white space of XML (blank, tab, line break)
    "! before and behind it - a text or a name keeps it, white space only is no value
    "! @parameter name | the local name of the element; its ending tells the type
    CLASS-METHODS trim
      IMPORTING
        name          TYPE string
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS behind
      IMPORTING
        path          TYPE string
        prefix        TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS join
      IMPORTING
        first         TYPE string
        second        TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS zabapdoc_cl_adoc_einv_ubl IMPLEMENTATION.

  METHOD write.

    DATA lv_profile TYPE string.
    DATA lv_guideline TYPE string.
    DATA ls_invoice LIKE invoice.
    DATA lo_writer TYPE REF TO zabapdoc_cl_adoc_einv_ubl.
    DATA temp1 TYPE xsdboolean.
    lv_profile = to_upper( profile ).
    IF lv_profile <> zabapdoc_cl_adoc_einv=>profiles-en16931 AND lv_profile <> zabapdoc_cl_adoc_einv=>profiles-xrechnung.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
        EXPORTING
          val = |Profile { profile } does not exist in UBL|.
    ENDIF.
    lv_guideline = zabapdoc_cl_adoc_einv_cii=>guideline_id( lv_profile ).

    ls_invoice = invoice.
    IF ls_invoice-type_code IS INITIAL.
      ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-invoice.
    ENDIF.
    IF     ls_invoice-type_code <> zabapdoc_cl_adoc_einv=>type_codes-invoice
       AND ls_invoice-type_code <> zabapdoc_cl_adoc_einv=>type_codes-credit_note
       AND ls_invoice-type_code <> zabapdoc_cl_adoc_einv=>type_codes-corrected
       AND ls_invoice-type_code <> zabapdoc_cl_adoc_einv=>type_codes-self_billed.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
        EXPORTING
          val = |Document type { ls_invoice-type_code } is not supported|.
    ENDIF.
    IF ls_invoice-business_process IS INITIAL AND lv_profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung.
      ls_invoice-business_process = zabapdoc_cl_adoc_einv_cii=>business_process_xrechnung.
    ENDIF.

    CREATE OBJECT lo_writer TYPE zabapdoc_cl_adoc_einv_ubl.
    lo_writer->mv_currency = ls_invoice-currency.
    temp1 = boolc( ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note ).
    lo_writer->mv_credit = temp1.
    lo_writer->document( invoice = ls_invoice
                         profile = lv_guideline ).

    result = zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lo_writer->mv_xml ).

  ENDMETHOD.

  METHOD tax_point_code_ubl.

    DATA temp27 TYPE string.
    CASE cii.
      WHEN `5`.
        temp27 = `3`.
      WHEN `29`.
        temp27 = `35`.
      WHEN `72`.
        temp27 = `432`.
      WHEN OTHERS.
        temp27 = cii.
    ENDCASE.
    result = temp27.

  ENDMETHOD.

  METHOD tax_point_code_cii.

    DATA temp28 TYPE string.
    CASE ubl.
      WHEN `3`.
        temp28 = `5`.
      WHEN `35`.
        temp28 = `29`.
      WHEN `432`.
        temp28 = `72`.
      WHEN OTHERS.
        temp28 = ubl.
    ENDCASE.
    result = temp28.

  ENDMETHOD.

  METHOD open.

    " the piece first: only `text = text && piece` is appended in place, a call in the
    " expression makes the kernel copy the whole XML for each element
    DATA lv_piece TYPE string.
    lv_piece = |{ repeat( val = `  `
                                occ = mv_depth ) }<{ name }{ attributes }>\n|.
    mv_xml = mv_xml && lv_piece.
    mv_depth = mv_depth + 1.

  ENDMETHOD.

  METHOD close.
    DATA lv_piece TYPE string.

    mv_depth = mv_depth - 1.
    lv_piece = |{ repeat( val = `  `
                                occ = mv_depth ) }</{ name }>\n|.
    mv_xml = mv_xml && lv_piece.

  ENDMETHOD.

  METHOD leaf.
    DATA lv_piece TYPE string.

    IF val IS INITIAL.
      RETURN.
    ENDIF.
    lv_piece = |{ repeat( val = `  `
                                occ = mv_depth ) }<{ name }{ attributes }>|
                  && |{ zabapdoc_cl_adoc_einv_context=>c_escape_xml( val ) }</{ name }>\n|.
    mv_xml = mv_xml && lv_piece.

  ENDMETHOD.

  METHOD amount.

    DATA temp29 TYPE string.
    IF currency IS INITIAL.
      temp29 = mv_currency.
    ELSE.
      temp29 = currency.
    ENDIF.
    leaf( name       = name
          val        = |{ val }|
          attributes = attribute( name = `currencyID`
                                  val  = temp29 ) ).

  ENDMETHOD.

  METHOD date.

    IF val IS INITIAL.
      RETURN.
    ENDIF.
    leaf( name = name
          val  = |{ val(4) }-{ val+4(2) }-{ val+6(2) }| ).

  ENDMETHOD.

  METHOD attribute.

    IF val IS INITIAL.
      RETURN.
    ENDIF.
    result = | { name }="{ zabapdoc_cl_adoc_einv_context=>c_escape_xml( val ) }"|.

  ENDMETHOD.

  METHOD decimal.

    result = |{ val }|.
    IF result NS `.`.
      RETURN.
    ENDIF.
    WHILE substring( val = result
                     off = strlen( result ) - 1 ) = `0`.
      result = substring( val = result
                          len = strlen( result ) - 1 ).
    ENDWHILE.
    IF substring( val = result
                  off = strlen( result ) - 1 ) = `.`.
      result = substring( val = result
                          len = strlen( result ) - 1 ).
    ENDIF.

  ENDMETHOD.

  METHOD document.

    DATA temp30 TYPE string.
    DATA lv_root LIKE temp30.
    DATA temp31 TYPE string.
    DATA ls_note LIKE LINE OF invoice-t_note.
      DATA temp32 TYPE string.
    DATA lv_creditor LIKE invoice-payment-mandate-creditor_id.
    DATA temp33 TYPE string.
    DATA ls_charge LIKE LINE OF invoice-t_allowance_charge.
    DATA ls_line LIKE LINE OF invoice-t_line.
    IF mv_credit = abap_true.
      temp30 = `CreditNote`.
    ELSE.
      temp30 = `Invoice`.
    ENDIF.
    lv_root = temp30.

    mv_xml = |<?xml version="1.0" encoding="UTF-8"?>\n|.
    IF mv_credit = abap_true.
      temp31 = namespace-credit_note.
    ELSE.
      temp31 = namespace-invoice.
    ENDIF.
    open( name       = lv_root
          attributes = attribute( name = `xmlns`
                                  val  = temp31 )
                    && attribute( name = `xmlns:cac`
                                  val  = namespace-cac )
                    && attribute( name = `xmlns:cbc`
                                  val  = namespace-cbc ) ).

    leaf( name = `cbc:CustomizationID`
          val  = profile ).
    leaf( name = `cbc:ProfileID`
          val  = invoice-business_process ).
    leaf( name = `cbc:ID`
          val  = invoice-number ).
    date( name = `cbc:IssueDate`
          val  = invoice-issue_date ).
    IF mv_credit = abap_true.
      date( name = `cbc:TaxPointDate`
            val  = invoice-tax_point_date ).
      leaf( name = `cbc:CreditNoteTypeCode`
            val  = invoice-type_code ).
    ELSE.
      date( name = `cbc:DueDate`
            val  = invoice-due_date ).
      leaf( name = `cbc:InvoiceTypeCode`
            val  = invoice-type_code ).
    ENDIF.
    " the subject code of a note in front of its text, between two #
    LOOP AT invoice-t_note INTO ls_note.
      IF ls_note-subject_code IS INITIAL.
        temp32 = ls_note-text.
      ELSE.
        temp32 = |#{ ls_note-subject_code }#{ ls_note-text }|.
      ENDIF.
      leaf( name = `cbc:Note`
            val  = temp32 ).
    ENDLOOP.
    IF mv_credit = abap_false.
      date( name = `cbc:TaxPointDate`
            val  = invoice-tax_point_date ).
    ENDIF.
    leaf( name = `cbc:DocumentCurrencyCode`
          val  = invoice-currency ).
    leaf( name = `cbc:TaxCurrencyCode`
          val  = invoice-tax_currency ).
    leaf( name = `cbc:AccountingCost`
          val  = invoice-accounting_ref ).
    leaf( name = `cbc:BuyerReference`
          val  = invoice-buyer_reference ).
    IF    invoice-period_start   IS NOT INITIAL
       OR invoice-period_end     IS NOT INITIAL
       OR invoice-tax_point_code IS NOT INITIAL.
      open( `cac:InvoicePeriod` ).
      date( name = `cbc:StartDate`
            val  = invoice-period_start ).
      date( name = `cbc:EndDate`
            val  = invoice-period_end ).
      leaf( name = `cbc:DescriptionCode`
            val  = tax_point_code_ubl( invoice-tax_point_code ) ).
      close( `cac:InvoicePeriod` ).
    ENDIF.

    references( invoice ).

    " the creditor identifier (BT-90) is an identification of the payee, or of the seller
    lv_creditor = invoice-payment-mandate-creditor_id.
    IF invoice-payee IS INITIAL.
      temp33 = lv_creditor.
    ELSE.
      CLEAR temp33.
    ENDIF.
    party( name        = `cac:AccountingSupplierParty`
           party       = invoice-seller
           creditor_id = temp33
           seller      = abap_true ).
    party( name  = `cac:AccountingCustomerParty`
           party = invoice-buyer ).

    IF invoice-payee IS NOT INITIAL.
      open( `cac:PayeeParty` ).
      identifications( t_id        = invoice-payee-t_id
                       creditor_id = lv_creditor ).
      IF invoice-payee-name IS NOT INITIAL.
        open( `cac:PartyName` ).
        leaf( name = `cbc:Name`
              val  = invoice-payee-name ).
        close( `cac:PartyName` ).
      ENDIF.
      IF invoice-payee-legal_id-id IS NOT INITIAL.
        open( `cac:PartyLegalEntity` ).
        leaf( name       = `cbc:CompanyID`
              val        = invoice-payee-legal_id-id
              attributes = attribute( name = `schemeID`
                                      val  = invoice-payee-legal_id-scheme ) ).
        close( `cac:PartyLegalEntity` ).
      ENDIF.
      close( `cac:PayeeParty` ).
    ENDIF.

    IF invoice-tax_representative IS NOT INITIAL.
      open( `cac:TaxRepresentativeParty` ).
      IF invoice-tax_representative-name IS NOT INITIAL.
        open( `cac:PartyName` ).
        leaf( name = `cbc:Name`
              val  = invoice-tax_representative-name ).
        close( `cac:PartyName` ).
      ENDIF.
      address( name    = `cac:PostalAddress`
               address = invoice-tax_representative-address ).
      tax_scheme( company_id = invoice-tax_representative-vat_id
                  scheme     = `VAT` ).
      close( `cac:TaxRepresentativeParty` ).
    ENDIF.

    delivery( invoice ).
    payment( invoice ).

    LOOP AT invoice-t_allowance_charge INTO ls_charge.
      open( `cac:AllowanceCharge` ).
      allowance_charge( charge      = ls_charge-charge
                        reason_code = ls_charge-reason_code
                        reason      = ls_charge-reason
                        percent     = ls_charge-percent
                        amount      = ls_charge-amount
                        base_amount = ls_charge-base_amount ).
      tax_category( name     = `cac:TaxCategory`
                    category = ls_charge-vat_category
                    rate     = ls_charge-vat_rate ).
      close( `cac:AllowanceCharge` ).
    ENDLOOP.

    totals( invoice ).

    LOOP AT invoice-t_line INTO ls_line.
      line( ls_line ).
    ENDLOOP.

    close( lv_root ).

  ENDMETHOD.

  METHOD references.
      DATA temp34 TYPE string.
    DATA ls_preceding LIKE LINE OF invoice-t_preceding.

    IF invoice-order_ref IS NOT INITIAL OR invoice-sales_order_ref IS NOT INITIAL.
      open( `cac:OrderReference` ).
      " the identifier of the order is mandatory in UBL: NA when there is a sales order only
      IF invoice-order_ref IS INITIAL.
        temp34 = `NA`.
      ELSE.
        temp34 = invoice-order_ref.
      ENDIF.
      leaf( name = `cbc:ID`
            val  = temp34 ).
      leaf( name = `cbc:SalesOrderID`
            val  = invoice-sales_order_ref ).
      close( `cac:OrderReference` ).
    ENDIF.
    LOOP AT invoice-t_preceding INTO ls_preceding.
      open( `cac:BillingReference` ).
      open( `cac:InvoiceDocumentReference` ).
      leaf( name = `cbc:ID`
            val  = ls_preceding-number ).
      date( name = `cbc:IssueDate`
            val  = ls_preceding-issue_date ).
      close( `cac:InvoiceDocumentReference` ).
      close( `cac:BillingReference` ).
    ENDLOOP.
    reference( name = `cac:DespatchDocumentReference`
               id   = invoice-despatch_advice_ref ).
    reference( name = `cac:ReceiptDocumentReference`
               id   = invoice-receiving_advice_ref ).
    IF mv_credit = abap_true.
      reference( name = `cac:ContractDocumentReference`
                 id   = invoice-contract_ref ).
      additional( invoice ).
      reference( name = `cac:OriginatorDocumentReference`
                 id   = invoice-tender_ref ).
    ELSE.
      reference( name = `cac:OriginatorDocumentReference`
                 id   = invoice-tender_ref ).
      reference( name = `cac:ContractDocumentReference`
                 id   = invoice-contract_ref ).
      additional( invoice ).
      reference( name = `cac:ProjectReference`
                 id   = invoice-project_ref ).
    ENDIF.

  ENDMETHOD.

  METHOD reference.

    IF id IS INITIAL.
      RETURN.
    ENDIF.
    open( name ).
    leaf( name = `cbc:ID`
          val  = id ).
    close( name ).

  ENDMETHOD.

  METHOD additional.

    DATA ls_attachment LIKE LINE OF invoice-t_attachment.
    LOOP AT invoice-t_attachment INTO ls_attachment.
      open( `cac:AdditionalDocumentReference` ).
      leaf( name = `cbc:ID`
            val  = ls_attachment-id ).
      leaf( name = `cbc:DocumentDescription`
            val  = ls_attachment-description ).
      IF ls_attachment-content IS NOT INITIAL OR ls_attachment-uri IS NOT INITIAL.
        open( `cac:Attachment` ).
        IF ls_attachment-content IS NOT INITIAL.
          leaf( name       = `cbc:EmbeddedDocumentBinaryObject`
                val        = zabapdoc_cl_adoc_einv_context=>conv_encode_x_base64( ls_attachment-content )
                attributes = attribute( name = `mimeCode`
                                        val  = ls_attachment-mime_code )
                          && attribute( name = `filename`
                                        val  = ls_attachment-filename ) ).
        ENDIF.
        IF ls_attachment-uri IS NOT INITIAL.
          open( `cac:ExternalReference` ).
          leaf( name = `cbc:URI`
                val  = ls_attachment-uri ).
          close( `cac:ExternalReference` ).
        ENDIF.
        close( `cac:Attachment` ).
      ENDIF.
      close( `cac:AdditionalDocumentReference` ).
    ENDLOOP.
    IF invoice-object_id-id IS NOT INITIAL.
      open( `cac:AdditionalDocumentReference` ).
      leaf( name       = `cbc:ID`
            val        = invoice-object_id-id
            attributes = attribute( name = `schemeID`
                                    val  = invoice-object_id-scheme ) ).
      leaf( name = `cbc:DocumentTypeCode`
            val  = `130` ).
      close( `cac:AdditionalDocumentReference` ).
    ENDIF.
    " a credit note has no project reference: BT-11 is a document of the type 50
    IF mv_credit = abap_true AND invoice-project_ref IS NOT INITIAL.
      open( `cac:AdditionalDocumentReference` ).
      leaf( name = `cbc:ID`
            val  = invoice-project_ref ).
      leaf( name = `cbc:DocumentTypeCode`
            val  = `50` ).
      close( `cac:AdditionalDocumentReference` ).
    ENDIF.

  ENDMETHOD.

  METHOD party.
    DATA temp35 TYPE string.

    open( name ).
    open( `cac:Party` ).
    leaf( name       = `cbc:EndpointID`
          val        = party-electronic_address-id
          attributes = attribute( name = `schemeID`
                                  val  = party-electronic_address-scheme ) ).
    identifications( t_id        = party-t_id
                     creditor_id = creditor_id ).
    IF party-trading_name IS NOT INITIAL.
      open( `cac:PartyName` ).
      leaf( name = `cbc:Name`
            val  = party-trading_name ).
      close( `cac:PartyName` ).
    ENDIF.
    address( name    = `cac:PostalAddress`
             address = party-address ).
    tax_scheme( company_id = party-vat_id
                scheme     = `VAT` ).
    IF seller = abap_true.
      tax_scheme( company_id = party-tax_id
                  scheme     = `FC` ).
    ENDIF.
    open( `cac:PartyLegalEntity` ).
    leaf( name = `cbc:RegistrationName`
          val  = party-name ).
    leaf( name       = `cbc:CompanyID`
          val        = party-legal_id-id
          attributes = attribute( name = `schemeID`
                                  val  = party-legal_id-scheme ) ).
    IF seller = abap_true.
      temp35 = party-legal_info.
    ELSE.
      CLEAR temp35.
    ENDIF.
    leaf( name = `cbc:CompanyLegalForm`
          val  = temp35 ).
    close( `cac:PartyLegalEntity` ).
    IF party-contact IS NOT INITIAL.
      open( `cac:Contact` ).
      leaf( name = `cbc:Name`
            val  = party-contact-name ).
      leaf( name = `cbc:Telephone`
            val  = party-contact-phone ).
      leaf( name = `cbc:ElectronicMail`
            val  = party-contact-email ).
      close( `cac:Contact` ).
    ENDIF.
    close( `cac:Party` ).
    close( name ).

  ENDMETHOD.

  METHOD identifications.

    " a row without an identifier would be an empty element, which UBL does not allow
    DATA ls_id LIKE LINE OF t_id.
    LOOP AT t_id INTO ls_id WHERE id IS NOT INITIAL.
      open( `cac:PartyIdentification` ).
      leaf( name       = `cbc:ID`
            val        = ls_id-id
            attributes = attribute( name = `schemeID`
                                    val  = ls_id-scheme ) ).
      close( `cac:PartyIdentification` ).
    ENDLOOP.
    IF creditor_id IS NOT INITIAL.
      open( `cac:PartyIdentification` ).
      leaf( name       = `cbc:ID`
            val        = creditor_id
            attributes = ` schemeID="SEPA"` ).
      close( `cac:PartyIdentification` ).
    ENDIF.

  ENDMETHOD.

  METHOD address.

    IF address IS INITIAL.
      RETURN.
    ENDIF.
    open( name ).
    leaf( name = `cbc:StreetName`
          val  = address-line1 ).
    leaf( name = `cbc:AdditionalStreetName`
          val  = address-line2 ).
    leaf( name = `cbc:CityName`
          val  = address-city ).
    leaf( name = `cbc:PostalZone`
          val  = address-post_code ).
    leaf( name = `cbc:CountrySubentity`
          val  = address-subdivision ).
    IF address-line3 IS NOT INITIAL.
      open( `cac:AddressLine` ).
      leaf( name = `cbc:Line`
            val  = address-line3 ).
      close( `cac:AddressLine` ).
    ENDIF.
    IF address-country IS NOT INITIAL.
      open( `cac:Country` ).
      leaf( name = `cbc:IdentificationCode`
            val  = address-country ).
      close( `cac:Country` ).
    ENDIF.
    close( name ).

  ENDMETHOD.

  METHOD tax_scheme.

    IF company_id IS INITIAL.
      RETURN.
    ENDIF.
    open( `cac:PartyTaxScheme` ).
    leaf( name = `cbc:CompanyID`
          val  = company_id ).
    open( `cac:TaxScheme` ).
    leaf( name = `cbc:ID`
          val  = scheme ).
    close( `cac:TaxScheme` ).
    close( `cac:PartyTaxScheme` ).

  ENDMETHOD.

  METHOD tax_category.

    IF category IS INITIAL.
      RETURN.
    ENDIF.
    open( name ).
    leaf( name = `cbc:ID`
          val  = category ).
    " not subject to VAT: no rate at a line, an allowance or a charge - BR-O-05, -06, -07;
    " the rate of the breakdown (BT-119) is always there, 0 then - BR-DE-14
    IF category <> `O` OR breakdown = abap_true.
      leaf( name = `cbc:Percent`
            val  = decimal( rate ) ).
    ENDIF.
    leaf( name = `cbc:TaxExemptionReasonCode`
          val  = exemption_code ).
    leaf( name = `cbc:TaxExemptionReason`
          val  = exemption_reason ).
    open( `cac:TaxScheme` ).
    leaf( name = `cbc:ID`
          val  = `VAT` ).
    close( `cac:TaxScheme` ).
    close( name ).

  ENDMETHOD.

  METHOD delivery.

    DATA ls_delivery LIKE invoice-delivery.
    ls_delivery = invoice-delivery.
    IF ls_delivery IS INITIAL.
      RETURN.
    ENDIF.
    open( `cac:Delivery` ).
    date( name = `cbc:ActualDeliveryDate`
          val  = ls_delivery-date ).
    IF ls_delivery-location_id-id IS NOT INITIAL OR ls_delivery-address IS NOT INITIAL.
      open( `cac:DeliveryLocation` ).
      leaf( name       = `cbc:ID`
            val        = ls_delivery-location_id-id
            attributes = attribute( name = `schemeID`
                                    val  = ls_delivery-location_id-scheme ) ).
      address( name    = `cac:Address`
               address = ls_delivery-address ).
      close( `cac:DeliveryLocation` ).
    ENDIF.
    IF ls_delivery-party_name IS NOT INITIAL.
      open( `cac:DeliveryParty` ).
      open( `cac:PartyName` ).
      leaf( name = `cbc:Name`
            val  = ls_delivery-party_name ).
      close( `cac:PartyName` ).
      close( `cac:DeliveryParty` ).
    ENDIF.
    close( `cac:Delivery` ).

  ENDMETHOD.

  METHOD payment.

    DATA ls_payment LIKE invoice-payment.
    DATA lt_account LIKE ls_payment-t_account.
      DATA lv_first LIKE abap_true.
      DATA ls_account LIKE LINE OF lt_account.
    ls_payment = invoice-payment.

    " one payment means per credit transfer account, the first one carries the text
    " (BT-82, once in an invoice - UBL-SR-46), the due date of a credit note, the
    " card and the mandate
    lt_account = ls_payment-t_account.
    IF lt_account IS INITIAL.
      INSERT INITIAL LINE INTO TABLE lt_account.
    ENDIF.
    " a credit note has the due date in the payment means only: without a code of its own it
    " gets 1 - instrument not defined (UNTDID 4461)
    IF ls_payment-means_code IS INITIAL AND mv_credit = abap_true AND invoice-due_date IS NOT INITIAL.
      ls_payment-means_code = `1`.
    ENDIF.
    IF ls_payment-means_code IS NOT INITIAL.
      lv_first = abap_true.
      LOOP AT lt_account INTO ls_account.
        open( `cac:PaymentMeans` ).
        leaf( name       = `cbc:PaymentMeansCode`
              val        = ls_payment-means_code
              attributes = attribute( name = `name`
                                      val  = ls_payment-means_text ) ).
        IF lv_first = abap_true AND mv_credit = abap_true.
          date( name = `cbc:PaymentDueDate`
                val  = invoice-due_date ).
        ENDIF.
        leaf( name = `cbc:PaymentID`
              val  = ls_payment-remittance ).
        IF lv_first = abap_true AND ls_payment-card IS NOT INITIAL.
          open( `cac:CardAccount` ).
          leaf( name = `cbc:PrimaryAccountNumberID`
                val  = ls_payment-card-number ).
          leaf( name = `cbc:NetworkID`
                val  = card_network ).
          leaf( name = `cbc:HolderName`
                val  = ls_payment-card-holder ).
          close( `cac:CardAccount` ).
        ENDIF.
        IF ls_account IS NOT INITIAL.
          open( `cac:PayeeFinancialAccount` ).
          leaf( name = `cbc:ID`
                val  = ls_account-id ).
          leaf( name = `cbc:Name`
                val  = ls_account-name ).
          IF ls_account-provider_id IS NOT INITIAL.
            open( `cac:FinancialInstitutionBranch` ).
            leaf( name = `cbc:ID`
                  val  = ls_account-provider_id ).
            close( `cac:FinancialInstitutionBranch` ).
          ENDIF.
          close( `cac:PayeeFinancialAccount` ).
        ENDIF.
        IF     lv_first = abap_true
           AND ( ls_payment-mandate-id IS NOT INITIAL OR ls_payment-mandate-debited_account IS NOT INITIAL ).
          open( `cac:PaymentMandate` ).
          leaf( name = `cbc:ID`
                val  = ls_payment-mandate-id ).
          IF ls_payment-mandate-debited_account IS NOT INITIAL.
            open( `cac:PayerFinancialAccount` ).
            leaf( name = `cbc:ID`
                  val  = ls_payment-mandate-debited_account ).
            close( `cac:PayerFinancialAccount` ).
          ENDIF.
          close( `cac:PaymentMandate` ).
        ENDIF.
        close( `cac:PaymentMeans` ).
        lv_first = abap_false.
        CLEAR ls_payment-means_text.
      ENDLOOP.
    ENDIF.

    IF ls_payment-terms IS NOT INITIAL.
      open( `cac:PaymentTerms` ).
      leaf( name = `cbc:Note`
            val  = ls_payment-terms ).
      close( `cac:PaymentTerms` ).
    ENDIF.

  ENDMETHOD.

  METHOD totals.

    DATA ls_totals LIKE invoice-totals.
    DATA ls_vat LIKE LINE OF invoice-t_vat.
    DATA temp36 LIKE sy-subrc.
    DATA temp37 LIKE sy-subrc.
    ls_totals = invoice-totals.

    open( `cac:TaxTotal` ).
    amount( name = `cbc:TaxAmount`
            val  = ls_totals-vat_total ).
    LOOP AT invoice-t_vat INTO ls_vat.
      open( `cac:TaxSubtotal` ).
      amount( name = `cbc:TaxableAmount`
              val  = ls_vat-taxable_amount ).
      amount( name = `cbc:TaxAmount`
              val  = ls_vat-tax_amount ).
      tax_category( name             = `cac:TaxCategory`
                    category         = ls_vat-category
                    rate             = ls_vat-rate
                    breakdown        = abap_true
                    exemption_code   = ls_vat-exemption_code
                    exemption_reason = ls_vat-exemption_reason ).
      close( `cac:TaxSubtotal` ).
    ENDLOOP.
    close( `cac:TaxTotal` ).
    IF invoice-tax_currency IS NOT INITIAL AND invoice-tax_currency <> invoice-currency.
      open( `cac:TaxTotal` ).
      amount( name     = `cbc:TaxAmount`
              val      = ls_totals-vat_total_tax_currency
              currency = invoice-tax_currency ).
      close( `cac:TaxTotal` ).
    ENDIF.

    open( `cac:LegalMonetaryTotal` ).
    amount( name = `cbc:LineExtensionAmount`
            val  = ls_totals-line_total ).
    amount( name = `cbc:TaxExclusiveAmount`
            val  = ls_totals-net_total ).
    amount( name = `cbc:TaxInclusiveAmount`
            val  = ls_totals-gross_total ).
    IF NOT ( ls_totals-allowance_total IS NOT INITIAL ).
      READ TABLE invoice-t_allowance_charge WITH KEY charge = abap_false TRANSPORTING NO FIELDS.
      temp36 = sy-subrc.
    ENDIF.
    IF ls_totals-allowance_total IS NOT INITIAL
       OR temp36 = 0.
      amount( name = `cbc:AllowanceTotalAmount`
              val  = ls_totals-allowance_total ).
    ENDIF.
    IF NOT ( ls_totals-charge_total IS NOT INITIAL ).
      READ TABLE invoice-t_allowance_charge WITH KEY charge = abap_true TRANSPORTING NO FIELDS.
      temp37 = sy-subrc.
    ENDIF.
    IF ls_totals-charge_total IS NOT INITIAL
       OR temp37 = 0.
      amount( name = `cbc:ChargeTotalAmount`
              val  = ls_totals-charge_total ).
    ENDIF.
    IF ls_totals-paid IS NOT INITIAL.
      amount( name = `cbc:PrepaidAmount`
              val  = ls_totals-paid ).
    ENDIF.
    IF ls_totals-rounding IS NOT INITIAL.
      amount( name = `cbc:PayableRoundingAmount`
              val  = ls_totals-rounding ).
    ENDIF.
    amount( name = `cbc:PayableAmount`
            val  = ls_totals-due ).
    close( `cac:LegalMonetaryTotal` ).

  ENDMETHOD.

  METHOD line.

    DATA temp38 TYPE string.
    DATA lv_line LIKE temp38.
    DATA temp39 TYPE string.
    DATA ls_charge LIKE LINE OF line-t_allowance_charge.
    DATA ls_class LIKE LINE OF line-t_classification.
    DATA ls_attribute LIKE LINE OF line-t_attribute.
    IF mv_credit = abap_true.
      temp38 = `cac:CreditNoteLine`.
    ELSE.
      temp38 = `cac:InvoiceLine`.
    ENDIF.
    lv_line = temp38.

    open( lv_line ).
    leaf( name = `cbc:ID`
          val  = line-id ).
    leaf( name = `cbc:Note`
          val  = line-note ).
    IF mv_credit = abap_true.
      temp39 = `cbc:CreditedQuantity`.
    ELSE.
      temp39 = `cbc:InvoicedQuantity`.
    ENDIF.
    leaf( name       = temp39
          val        = decimal( line-quantity )
          attributes = attribute( name = `unitCode`
                                  val  = line-unit ) ).
    amount( name = `cbc:LineExtensionAmount`
            val  = line-net_amount ).
    leaf( name = `cbc:AccountingCost`
          val  = line-accounting_ref ).
    IF line-period_start IS NOT INITIAL OR line-period_end IS NOT INITIAL.
      open( `cac:InvoicePeriod` ).
      date( name = `cbc:StartDate`
            val  = line-period_start ).
      date( name = `cbc:EndDate`
            val  = line-period_end ).
      close( `cac:InvoicePeriod` ).
    ENDIF.
    IF line-order_line_ref IS NOT INITIAL.
      open( `cac:OrderLineReference` ).
      leaf( name = `cbc:LineID`
            val  = line-order_line_ref ).
      close( `cac:OrderLineReference` ).
    ENDIF.
    IF line-object_id-id IS NOT INITIAL.
      open( `cac:DocumentReference` ).
      leaf( name       = `cbc:ID`
            val        = line-object_id-id
            attributes = attribute( name = `schemeID`
                                    val  = line-object_id-scheme ) ).
      leaf( name = `cbc:DocumentTypeCode`
            val  = `130` ).
      close( `cac:DocumentReference` ).
    ENDIF.
    LOOP AT line-t_allowance_charge INTO ls_charge.
      open( `cac:AllowanceCharge` ).
      allowance_charge( charge      = ls_charge-charge
                        reason_code = ls_charge-reason_code
                        reason      = ls_charge-reason
                        percent     = ls_charge-percent
                        amount      = ls_charge-amount
                        base_amount = ls_charge-base_amount ).
      close( `cac:AllowanceCharge` ).
    ENDLOOP.

    open( `cac:Item` ).
    leaf( name = `cbc:Description`
          val  = line-description ).
    leaf( name = `cbc:Name`
          val  = line-name ).
    IF line-buyer_item_id IS NOT INITIAL.
      open( `cac:BuyersItemIdentification` ).
      leaf( name = `cbc:ID`
            val  = line-buyer_item_id ).
      close( `cac:BuyersItemIdentification` ).
    ENDIF.
    IF line-seller_item_id IS NOT INITIAL.
      open( `cac:SellersItemIdentification` ).
      leaf( name = `cbc:ID`
            val  = line-seller_item_id ).
      close( `cac:SellersItemIdentification` ).
    ENDIF.
    IF line-standard_id-id IS NOT INITIAL.
      open( `cac:StandardItemIdentification` ).
      leaf( name       = `cbc:ID`
            val        = line-standard_id-id
            attributes = attribute( name = `schemeID`
                                    val  = line-standard_id-scheme ) ).
      close( `cac:StandardItemIdentification` ).
    ENDIF.
    IF line-origin_country IS NOT INITIAL.
      open( `cac:OriginCountry` ).
      leaf( name = `cbc:IdentificationCode`
            val  = line-origin_country ).
      close( `cac:OriginCountry` ).
    ENDIF.
    LOOP AT line-t_classification INTO ls_class.
      open( `cac:CommodityClassification` ).
      leaf( name       = `cbc:ItemClassificationCode`
            val        = ls_class-id
            attributes = attribute( name = `listID`
                                    val  = ls_class-scheme )
                      && attribute( name = `listVersionID`
                                    val  = ls_class-version ) ).
      close( `cac:CommodityClassification` ).
    ENDLOOP.
    tax_category( name     = `cac:ClassifiedTaxCategory`
                  category = line-vat_category
                  rate     = line-vat_rate ).
    LOOP AT line-t_attribute INTO ls_attribute.
      open( `cac:AdditionalItemProperty` ).
      leaf( name = `cbc:Name`
            val  = ls_attribute-name ).
      leaf( name = `cbc:Value`
            val  = ls_attribute-value ).
      close( `cac:AdditionalItemProperty` ).
    ENDLOOP.
    close( `cac:Item` ).

    open( `cac:Price` ).
    leaf( name       = `cbc:PriceAmount`
          val        = decimal( line-net_price )
          attributes = attribute( name = `currencyID`
                                  val  = mv_currency ) ).
    IF line-price_base_quantity IS NOT INITIAL.
      leaf( name       = `cbc:BaseQuantity`
            val        = decimal( line-price_base_quantity )
            attributes = attribute( name = `unitCode`
                                    val  = line-price_base_unit ) ).
    ENDIF.
    " the gross price is the base of the discount of the price
    IF line-gross_price IS NOT INITIAL.
      open( `cac:AllowanceCharge` ).
      leaf( name = `cbc:ChargeIndicator`
            val  = `false` ).
      leaf( name       = `cbc:Amount`
            val        = decimal( line-price_discount )
            attributes = attribute( name = `currencyID`
                                    val  = mv_currency ) ).
      leaf( name       = `cbc:BaseAmount`
            val        = decimal( line-gross_price )
            attributes = attribute( name = `currencyID`
                                    val  = mv_currency ) ).
      close( `cac:AllowanceCharge` ).
    ENDIF.
    close( `cac:Price` ).

    close( lv_line ).

  ENDMETHOD.

  METHOD allowance_charge.

    DATA temp40 TYPE string.
    DATA temp41 TYPE string.
    IF charge = abap_true.
      temp40 = `true`.
    ELSE.
      temp40 = `false`.
    ENDIF.
    leaf( name = `cbc:ChargeIndicator`
          val  = temp40 ).
    leaf( name = `cbc:AllowanceChargeReasonCode`
          val  = reason_code ).
    leaf( name = `cbc:AllowanceChargeReason`
          val  = reason ).
    IF percent IS NOT INITIAL.
      temp41 = decimal( percent ).
    ELSE.
      CLEAR temp41.
    ENDIF.
    leaf( name = `cbc:MultiplierFactorNumeric`
          val  = temp41 ).
    amount( name = `cbc:Amount`
            val  = amount ).
    IF base_amount IS NOT INITIAL.
      amount( name = `cbc:BaseAmount`
              val  = base_amount ).
    ENDIF.

  ENDMETHOD.

  METHOD read.

    DATA lo_reader TYPE REF TO zabapdoc_cl_adoc_einv_ubl.
    CREATE OBJECT lo_reader TYPE zabapdoc_cl_adoc_einv_ubl.
    CLEAR: gt_skipped, gt_finding.
    lo_reader->parse( xml ).
    result = lo_reader->ms_invoice.

  ENDMETHOD.

  METHOD skipped.

    result = gt_skipped.

  ENDMETHOD.

  METHOD findings.

    result = gt_finding.

  ENDMETHOD.

  METHOD parse.

    DATA lv_kind      TYPE string.
    DATA lv_name      TYPE string.
    DATA lv_value     TYPE string.
    DATA lt_attribute TYPE zabapdoc_cl_adoc_einv_context=>ty_t_xml_attribute.
    DATA lt_path      TYPE string_table.
    " the depth up to which a left out element reaches; 0: nothing left out
    DATA lv_skip      TYPE i.

    DATA lo_xml TYPE REF TO object.
            DATA temp42 LIKE LINE OF gt_skipped.
          DATA lv_depth TYPE i.
                FIELD-SYMBOLS <temp43> LIKE LINE OF lt_path.
                DATA temp44 LIKE sy-tabix.
    lo_xml = zabapdoc_cl_adoc_einv_context=>xml_reader_create( xml ).
    DO.
      zabapdoc_cl_adoc_einv_context=>xml_reader_next( EXPORTING reader      = lo_xml
                                                      IMPORTING kind        = lv_kind
                                                                name        = lv_name
                                                                value       = lv_value
                                                                t_attribute = lt_attribute ).
      CASE lv_kind.
        WHEN zabapdoc_cl_adoc_einv_context=>cs_xml_node-open.
          IF lt_path IS INITIAL.
            IF lv_name <> `Invoice` AND lv_name <> `CreditNote`.
              RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
                EXPORTING
                  val = |The root { lv_name } is neither Invoice nor CreditNote|.
            ENDIF.
            mv_root = lv_name.
          ENDIF.
          INSERT lv_name INTO TABLE lt_path.
          IF lv_skip > 0.
            CONTINUE.
          ENDIF.
          mv_path = behind( path   = concat_lines_of( table = lt_path
                                                      sep   = `/` )
                            prefix = mv_root ).
          mt_attribute = lt_attribute.
          CLEAR mv_text.
          IF mv_path IS NOT INITIAL AND element( path = mv_path closing = abap_false ) = abap_false.
            temp42 = |/{ mv_root }/{ mv_path }|.
            INSERT temp42 INTO TABLE gt_skipped.
            lv_skip = lines( lt_path ).
          ENDIF.

        WHEN zabapdoc_cl_adoc_einv_context=>cs_xml_node-value.
          mv_text = mv_text && lv_value.

        WHEN zabapdoc_cl_adoc_einv_context=>cs_xml_node-close.
          lv_depth = lines( lt_path ).
          CASE lv_skip.
            WHEN 0.
              mv_path = behind( path   = concat_lines_of( table = lt_path
                                                          sep   = `/` )
                                prefix = mv_root ).
              IF mv_path IS NOT INITIAL.
                mv_raw = mv_text.
                temp44 = sy-tabix.
                READ TABLE lt_path INDEX lv_depth ASSIGNING <temp43>.
                sy-tabix = temp44.
                IF sy-subrc <> 0.
                  ASSERT 1 = 0.
                ENDIF.
                mv_text = trim( name = <temp43>
                                text = mv_text ).
                element( path = mv_path closing = abap_true ).
                missing_numbers( ).
                broken_groups( ).
              ENDIF.
            WHEN lv_depth.
              lv_skip = 0.
          ENDCASE.
          DELETE lt_path INDEX lv_depth.
          CLEAR mv_text.

        WHEN OTHERS.
          EXIT.
      ENDCASE.
    ENDDO.

  ENDMETHOD.

  METHOD trim.

    " the white space of XML: blank, tab, line feed, carriage return
    DATA lv_space TYPE string.
    DATA lv_from TYPE i.
    DATA lv_to TYPE i.
    lv_space = |\t\n\r |.
    lv_from = 0.
    lv_to = strlen( text ).
    WHILE lv_from < lv_to AND find( val = lv_space sub = substring( val = text off = lv_from len = 1 ) ) >= 0.
      lv_from = lv_from + 1.
    ENDWHILE.
    WHILE lv_to > lv_from AND find( val = lv_space sub = substring( val = text off = lv_to - 1 len = 1 ) ) >= 0.
      lv_to = lv_to - 1.
    ENDWHILE.
    " a text and a name (xs:string) keep theirs - BR-DE-18 asks for the line feed behind
    " the payment terms - unless they are white space only; the types of a code, an
    " identifier, a number, a date and an indicator collapse it
    IF lv_from < lv_to AND NOT matches( val   = name
                                        regex = `.*(Code|ID|Amount|Quantity|Percent|Numeric|Date|DateTimeString|Indicator)` ).
      result = text.
    ELSE.
      result = substring( val = text off = lv_from len = lv_to - lv_from ).
    ENDIF.

  ENDMETHOD.

  METHOD behind.

    DATA lv_length TYPE i.
    lv_length = strlen( prefix ).
    IF strlen( path ) > lv_length AND substring( val = path len = lv_length + 1 ) = |{ prefix }/|.
      result = substring( val = path off = lv_length + 1 ).
    ENDIF.

  ENDMETHOD.

  METHOD join.

    DATA temp45 TYPE string.
    IF first IS INITIAL.
      temp45 = second.
    ELSEIF second IS INITIAL.
      temp45 = first.
    ELSE.
      temp45 = |{ first }\n{ second }|.
    ENDIF.
    result = temp45.

  ENDMETHOD.

  METHOD attr.

    DATA ls_attribute LIKE LINE OF mt_attribute.
    LOOP AT mt_attribute INTO ls_attribute WHERE name = name.
      result = ls_attribute-value.
      RETURN.
    ENDLOOP.

  ENDMETHOD.

  METHOD to_amount.

    DATA lv_text TYPE string.
        DATA temp46 LIKE LINE OF gt_skipped.
    DATA lv_dot TYPE i.
    lv_text = condense( mv_text ).
    number_read( ).
    TRY.
        result = lv_text.
      CATCH cx_sy_conversion_error.
        temp46 = |/{ mv_root }/{ mv_path } { mv_text }|.
        INSERT temp46 INTO TABLE gt_skipped.
        RETURN.
    ENDTRY.
    " the decimals as they are written - the rules count the characters behind the point,
    " the white space behind the number too
    lv_dot = find( val = lv_text sub = `.` ).
    IF lv_dot < 0.
      RETURN.
    ENDIF.
    IF strlen( lv_text ) - lv_dot - 1 > 2.
      found( rule = rule
             term = term
             text = |The amount { lv_text } has more than 2 decimals.| ).
    ELSEIF strlen( mv_raw ) - find( val = mv_raw sub = `.` ) - 1 > 2.
      found( rule = rule
             term = term
             text = |The amount { lv_text } has white space behind it, which counts as decimals.| ).
    ENDIF.

  ENDMETHOD.

  METHOD found.

    DATA temp47 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
    DATA temp18 TYPE string.
    CLEAR temp47.
    temp47-rule = rule.
    temp47-severity = severity.
    temp47-term = term.
    IF name IS NOT INITIAL.
      temp18 = |/{ name }|.
    ELSE.
      CLEAR temp18.
    ENDIF.
    temp47-path = |/{ mv_root }/{ mv_path }| && temp18.
    temp47-text = text.
    INSERT temp47 INTO TABLE gt_finding.

  ENDMETHOD.

  METHOD number_read.

    INSERT mv_path INTO TABLE mt_number.
    IF NOT matches( val   = condense( mv_text )
                    regex = `[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)` ).
      found( rule = `XML-SCHEMA`
             text = |The text "{ mv_text }" is no number.| ).
    ENDIF.
    " an amount names its currency: a code of ISO 4217, whichever the invoice has
    IF mv_path CP `*Amount` AND zabapdoc_cl_adoc_einv_code=>exists( list = zabapdoc_cl_adoc_einv_code=>list-currency
                                                                    code = attr( `currencyID` ) ) = abap_false.
      found( rule = `BR-CL-03`
             text = |The currency "{ attr( `currencyID` ) }" of an amount is no code of ISO 4217.| ).
    ENDIF.

  ENDMETHOD.

  METHOD need.

    DATA lv_number TYPE string.
    lv_number = |{ mv_path }/{ name }|.
    DELETE mt_number WHERE table_line = lv_number.
    IF sy-subrc <> 0.
      found( rule = rule
             term = term
             name = name
             text = text ).
    ENDIF.

  ENDMETHOD.

  METHOD broken_groups.
        DATA temp48 TYPE string.
        DATA temp19 TYPE string.

    CASE mv_path.
      WHEN `TaxTotal/TaxSubtotal/TaxCategory/TaxScheme/ID`
        OR `AllowanceCharge/TaxCategory/TaxScheme/ID`
        OR `InvoiceLine/Item/ClassifiedTaxCategory/TaxScheme/ID`
        OR `CreditNoteLine/Item/ClassifiedTaxCategory/TaxScheme/ID`.
        mv_vat_scheme = to_upper( condense( mv_text ) ).
      WHEN `InvoiceLine/Item/ClassifiedTaxCategory` OR `CreditNoteLine/Item/ClassifiedTaxCategory`.
        need_vat( category = mr_line->vat_category
                  rule     = `BR-CO-04`
                  term     = `BT-151` ).
      WHEN `AllowanceCharge/TaxCategory`.
        IF mr_charge->charge = abap_true.
          temp48 = `BR-37`.
        ELSE.
          temp48 = `BR-32`.
        ENDIF.
        IF mr_charge->charge = abap_true.
          temp19 = `BT-102`.
        ELSE.
          temp19 = `BT-95`.
        ENDIF.
        need_vat( category = mr_charge->vat_category
                  rule     = temp48
                  term     = temp19 ).
      WHEN `TaxTotal/TaxSubtotal/TaxCategory`.
        need_vat( category = mr_vat->category
                  rule     = `BR-47`
                  term     = `BT-118` ).
      WHEN `InvoicePeriod`.
        " the period may carry the code of the tax point date (BT-8) instead
        IF     ms_invoice-period_start IS INITIAL AND ms_invoice-period_end IS INITIAL
           AND ms_invoice-tax_point_code IS INITIAL.
          found( rule = `BR-CO-19`
                 term = `BG-14`
                 text = `The invoicing period has neither a start nor an end date.` ).
        ENDIF.
      WHEN `InvoiceLine/InvoicePeriod` OR `CreditNoteLine/InvoicePeriod`.
        IF mr_line->period_start IS INITIAL AND mr_line->period_end IS INITIAL.
          found( rule = `BR-CO-20`
                 term = `BG-26`
                 text = |The period of line { mr_line->id } has neither a start nor an end date.| ).
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD remittance_read.
      DATA temp49 LIKE LINE OF gt_skipped.

    IF ms_invoice-payment-remittance IS INITIAL.
      ms_invoice-payment-remittance = text.
    ELSEIF text IS NOT INITIAL AND ms_invoice-payment-remittance <> text.
      temp49 = |/{ mv_root }/{ mv_path } { text }|.
      INSERT temp49 INTO TABLE gt_skipped.
    ENDIF.

  ENDMETHOD.

  METHOD means_read.
    DATA temp50 LIKE LINE OF gt_skipped.

    " the model has one payment means: one with another code is not taken over
    IF ms_invoice-payment-means_code IS INITIAL.
      ms_invoice-payment-means_code = code.
      ms_invoice-payment-means_text = attr( `name` ).
    ENDIF.
    IF ms_invoice-payment-means_code = code.
      RETURN.
    ENDIF.
    temp50 = |/{ mv_root }/{ mv_path } { code }|.
    INSERT temp50 INTO TABLE gt_skipped.
    IF zabapdoc_cl_adoc_einv_code=>exists( list = zabapdoc_cl_adoc_einv_code=>list-payment_means
                                           code = code ) = abap_false.
      found( rule = `BR-CL-16`
             term = `BT-81`
             text = |The payment means code { code } is no code of UNTDID 4461.| ).
    ENDIF.

  ENDMETHOD.

  METHOD need_vat.

    " without a category its own rule is broken already
    IF category IS NOT INITIAL AND mv_vat_scheme <> `VAT`.
      found( rule = rule
             term = term
             text = |The tax scheme of the VAT category { category } is "{ mv_vat_scheme }", not VAT.| ).
    ENDIF.
    CLEAR mv_vat_scheme.

  ENDMETHOD.

  METHOD missing_numbers.
        DATA temp51 TYPE string.
        DATA temp52 TYPE string.
        DATA temp20 TYPE string.
        DATA temp53 TYPE string.
        DATA temp21 TYPE string.

    " the model holds a number, never a missing one - so it is seen here
    CASE mv_path.
      WHEN `InvoiceLine` OR `CreditNoteLine`.
        IF mv_root = `CreditNote`.
          temp51 = `CreditedQuantity`.
        ELSE.
          temp51 = `InvoicedQuantity`.
        ENDIF.
        need( name = temp51
              rule = `BR-22`
              term = `BT-129`
              text = |Line { mr_line->id } has no quantity.| ).
        need( name = `LineExtensionAmount`
              rule = `BR-24`
              term = `BT-131`
              text = |Line { mr_line->id } has no net amount.| ).
        need( name = `Price/PriceAmount`
              rule = `BR-26`
              term = `BT-146`
              text = |Line { mr_line->id } has no net price.| ).
      WHEN `InvoiceLine/AllowanceCharge` OR `CreditNoteLine/AllowanceCharge`.
        IF mr_line_charge->charge = abap_true.
          temp52 = `BR-43`.
        ELSE.
          temp52 = `BR-41`.
        ENDIF.
        IF mr_line_charge->charge = abap_true.
          temp20 = `BT-141`.
        ELSE.
          temp20 = `BT-136`.
        ENDIF.
        need( name = `Amount`
              rule = temp52
              term = temp20
              text = |An allowance or a charge of line { mr_line->id } has no amount.| ).
      WHEN `AllowanceCharge`.
        IF mr_charge->charge = abap_true.
          temp53 = `BR-36`.
        ELSE.
          temp53 = `BR-31`.
        ENDIF.
        IF mr_charge->charge = abap_true.
          temp21 = `BT-99`.
        ELSE.
          temp21 = `BT-92`.
        ENDIF.
        need( name = `Amount`
              rule = temp53
              term = temp21
              text = `An allowance or a charge of the document has no amount.` ).
      WHEN `TaxTotal/TaxSubtotal`.
        need( name = `TaxableAmount`
              rule = `BR-45`
              term = `BT-116`
              text = `A row of the VAT breakdown has no taxable amount.` ).
        need( name = `TaxAmount`
              rule = `BR-46`
              term = `BT-117`
              text = `A row of the VAT breakdown has no tax amount.` ).
        " not subject to VAT: no rate needed
        IF mr_vat->category <> `O`.
          need( name = `TaxCategory/Percent`
                rule = `BR-48`
                term = `BT-119`
                text = `A row of the VAT breakdown has no rate.` ).
        ENDIF.
      WHEN `LegalMonetaryTotal`.
        need( name = `LineExtensionAmount`
              rule = `BR-12`
              term = `BT-106`
              text = `The sum of the line net amounts is missing.` ).
        need( name = `TaxExclusiveAmount`
              rule = `BR-13`
              term = `BT-109`
              text = `The total without VAT is missing.` ).
        need( name = `TaxInclusiveAmount`
              rule = `BR-14`
              term = `BT-112`
              text = `The total with VAT is missing.` ).
        need( name = `PayableAmount`
              rule = `BR-15`
              term = `BT-115`
              text = `The amount due is missing.` ).
    ENDCASE.

  ENDMETHOD.

  METHOD to_decimal.

    " a variable in between: a failed conversion of the result of a call may not be catchable
    DATA lv_text TYPE string.
        DATA temp54 LIKE LINE OF gt_skipped.
    lv_text = condense( mv_text ).
    number_read( ).
    TRY.
        result = lv_text.
      CATCH cx_sy_conversion_error.
        temp54 = |/{ mv_root }/{ mv_path } { mv_text }|.
        INSERT temp54 INTO TABLE gt_skipped.
    ENDTRY.

  ENDMETHOD.

  METHOD to_date.

    DATA lv_text TYPE string.
    DATA lv_digits TYPE string.
      DATA temp55 LIKE LINE OF gt_skipped.
    lv_text = condense( mv_text ).
    " xs:date may end with a time zone - Z, +hh:mm or -hh:mm: the date is the one before it
    IF matches( val = lv_text regex = `.{10}(Z|[+-][0-9]{2}:[0-9]{2})` ).
      lv_text = substring( val = lv_text len = 10 ).
    ENDIF.
    lv_digits = replace( val  = lv_text
                               sub  = `-`
                               with = ``
                               occ  = 0 ).
    IF     strlen( lv_text ) = 10 AND substring( val = lv_text off = 4 len = 1 ) = `-`
       AND substring( val = lv_text off = 7 len = 1 ) = `-`
       AND strlen( lv_digits ) = 8 AND lv_digits CO `0123456789` AND is_date( lv_digits ) = abap_true.
      result = lv_digits.
    ELSE.
      temp55 = |/{ mv_root }/{ mv_path } { mv_text }|.
      INSERT temp55 INTO TABLE gt_skipped.
      found( rule = `XML-SCHEMA`
             text = |The text "{ mv_text }" is no date YYYY-MM-DD.| ).
    ENDIF.

  ENDMETHOD.

  METHOD is_date.

    DATA temp56 TYPE i.
    DATA lv_year LIKE temp56.
    DATA temp57 TYPE i.
    DATA lv_month LIKE temp57.
    DATA temp58 TYPE i.
    DATA lv_day LIKE temp58.
    DATA lv_leap TYPE abap_bool.
    DATA temp2 TYPE xsdboolean.
    DATA temp59 TYPE i.
        DATA temp22 TYPE i.
    DATA lv_last LIKE temp59.
    DATA temp3 TYPE xsdboolean.
    temp56 = substring( val = digits off = 0 len = 4 ).
    lv_year = temp56.
    temp57 = substring( val = digits off = 4 len = 2 ).
    lv_month = temp57.
    temp58 = substring( val = digits off = 6 len = 2 ).
    lv_day = temp58.
    temp2 = boolc( lv_year MOD 400 = 0 OR ( lv_year MOD 4 = 0 AND lv_year MOD 100 <> 0 ) ).
    lv_leap = temp2.
    CASE lv_month.
      WHEN 2.
        IF lv_leap = abap_true.
          temp22 = 29.
        ELSE.
          temp22 = 28.
        ENDIF.
        temp59 = temp22.
      WHEN 4 OR 6 OR 9 OR 11.
        temp59 = 30.
      WHEN OTHERS.
        temp59 = 31.
    ENDCASE.
    lv_last = temp59.

    temp3 = boolc( lv_year > 0 AND lv_month BETWEEN 1 AND 12 AND lv_day BETWEEN 1 AND lv_last ).
    result = temp3.

  ENDMETHOD.

  METHOD element.
    DATA temp60 TYPE string.
    DATA lv_value LIKE temp60.
    DATA temp61 TYPE string.
    DATA lv_line LIKE temp61.
    DATA lv_rest TYPE string.
    DATA temp62 TYPE string_table.
    DATA lt_party LIKE temp62.
    DATA lv_party LIKE LINE OF lt_party.
      DATA lv_index LIKE sy-tabix.
          DATA temp64 LIKE REF TO ms_invoice-tax_representative.
DATA temp23 LIKE REF TO ms_invoice-payee.
DATA temp31 LIKE REF TO ms_invoice-buyer.
DATA temp1 LIKE REF TO ms_invoice-seller.
DATA temp5 LIKE mr_party.
          DATA temp4 TYPE xsdboolean.
      DATA temp65 LIKE REF TO ms_invoice-delivery-address.
    DATA lv_preceding TYPE i.
        DATA temp6 TYPE xsdboolean.
        DATA temp2 TYPE xsdboolean.
          DATA temp66 TYPE zabapdoc_cl_adoc_einv=>ty_s_note.
          DATA ls_note LIKE temp66.
            DATA lv_end TYPE i.
        DATA temp67 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice-order_ref.
          FIELD-SYMBOLS <temp68> LIKE LINE OF ms_invoice-t_preceding.
          DATA temp69 LIKE sy-tabix.
          FIELD-SYMBOLS <temp70> LIKE LINE OF ms_invoice-t_preceding.
          DATA temp71 LIKE sy-tabix.
              DATA temp72 LIKE LINE OF gt_skipped.
        DATA temp73 TYPE string.
        DATA temp74 TYPE zabapdoc_cl_adoc_einv=>ty_s_attachment-description.
        DATA temp75 TYPE zabapdoc_cl_adoc_einv=>ty_s_attachment-uri.
        DATA temp76 TYPE zabapdoc_cl_adoc_einv=>ty_s_card-number.
        DATA temp77 TYPE zabapdoc_cl_adoc_einv=>ty_s_card-holder.
        DATA temp78 TYPE zabapdoc_cl_adoc_einv=>ty_s_mandate-id.
        DATA temp79 TYPE zabapdoc_cl_adoc_einv=>ty_s_mandate-debited_account.
          DATA temp7 TYPE xsdboolean.
          DATA temp80 TYPE string.
          DATA temp24 TYPE string.
          DATA temp81 TYPE string.
          DATA temp25 TYPE string.

    result = abap_true.
    IF closing = abap_true.
      temp60 = mv_text.
    ELSE.
      CLEAR temp60.
    ENDIF.
    lv_value = temp60.

    " a line
    IF mv_root = `CreditNote`.
      temp61 = `CreditNoteLine`.
    ELSE.
      temp61 = `InvoiceLine`.
    ENDIF.
    lv_line = temp61.
    IF path = lv_line.
      IF closing = abap_false.
        INSERT INITIAL LINE INTO TABLE ms_invoice-t_line REFERENCE INTO mr_line.
      ENDIF.
      RETURN.
    ENDIF.
    lv_rest = behind( path   = path
                            prefix = lv_line ).
    IF lv_rest IS NOT INITIAL.
      result = line_element( path = lv_rest closing = closing ).
      RETURN.
    ENDIF.

    " the parties
    CLEAR temp62.
    INSERT `AccountingSupplierParty/Party` INTO TABLE temp62.
    INSERT `AccountingCustomerParty/Party` INTO TABLE temp62.
    INSERT `PayeeParty` INTO TABLE temp62.
    INSERT `TaxRepresentativeParty` INTO TABLE temp62.
    lt_party = temp62.
    LOOP AT lt_party INTO lv_party.
      lv_index = sy-tabix.
      IF path = lv_party.
        IF closing = abap_false.
          GET REFERENCE OF ms_invoice-tax_representative INTO temp64.
GET REFERENCE OF ms_invoice-payee INTO temp23.
GET REFERENCE OF ms_invoice-buyer INTO temp31.
GET REFERENCE OF ms_invoice-seller INTO temp1.
CASE lv_index.
  WHEN 1.
    temp5 = temp1.
  WHEN 2.
    temp5 = temp31.
  WHEN 3.
    temp5 = temp23.
  WHEN OTHERS.
    temp5 = temp64.
ENDCASE.
mr_party = temp5.
          temp4 = boolc( lv_index <= 2 ).
          mv_trading = temp4.
        ENDIF.
        RETURN.
      ENDIF.
      lv_rest = behind( path   = path
                        prefix = lv_party ).
      IF lv_rest IS NOT INITIAL.
        result = party_element( path = lv_rest closing = closing ).
        RETURN.
      ENDIF.
    ENDLOOP.

    " the addresses of the delivery
    lv_rest = behind( path   = path
                      prefix = `Delivery/DeliveryLocation/Address` ).
    IF lv_rest IS NOT INITIAL.
      GET REFERENCE OF ms_invoice-delivery-address INTO temp65.
result = address_element( path    = lv_rest
                                closing = closing
                                address = temp65 ).
      RETURN.
    ENDIF.

    " what is opened: the rows of repeated groups
    IF closing = abap_false.
      CASE path.
        WHEN `BillingReference/InvoiceDocumentReference`.
          INSERT INITIAL LINE INTO TABLE ms_invoice-t_preceding.
        WHEN `AdditionalDocumentReference`.
          CLEAR: ms_document, mv_doc_type, mv_doc_scheme.
        WHEN `PaymentMeans/PayeeFinancialAccount`.
          INSERT INITIAL LINE INTO TABLE ms_invoice-payment-t_account REFERENCE INTO mr_account.
        WHEN `AllowanceCharge`.
          INSERT INITIAL LINE INTO TABLE ms_invoice-t_allowance_charge REFERENCE INTO mr_charge.
        WHEN `TaxTotal/TaxSubtotal`.
          INSERT INITIAL LINE INTO TABLE ms_invoice-t_vat REFERENCE INTO mr_vat.
      ENDCASE.
    ENDIF.
    lv_preceding = lines( ms_invoice-t_preceding ).

    CASE path.
      " the containers
      WHEN `InvoicePeriod`
        OR `OrderReference`
        OR `BillingReference`
        OR `BillingReference/InvoiceDocumentReference`
        OR `DespatchDocumentReference`
        OR `ReceiptDocumentReference`
        OR `OriginatorDocumentReference`
        OR `ContractDocumentReference`
        OR `ProjectReference`
        OR `AdditionalDocumentReference/Attachment`
        OR `AdditionalDocumentReference/Attachment/ExternalReference`
        OR `AccountingSupplierParty`
        OR `AccountingCustomerParty`
        OR `Delivery`
        OR `Delivery/DeliveryLocation`
        OR `Delivery/DeliveryParty`
        OR `Delivery/DeliveryParty/PartyName`
        OR `PaymentMeans`
        OR `PaymentMeans/CardAccount`
        OR `PaymentMeans/CardAccount/NetworkID`
        OR `PaymentMeans/PayeeFinancialAccount`
        OR `PaymentMeans/PayeeFinancialAccount/FinancialInstitutionBranch`
        OR `PaymentMeans/PaymentMandate`
        OR `PaymentMeans/PaymentMandate/PayerFinancialAccount`
        OR `PaymentTerms`
        OR `AllowanceCharge`
        OR `AllowanceCharge/TaxCategory`
        OR `AllowanceCharge/TaxCategory/TaxScheme`
        OR `AllowanceCharge/TaxCategory/TaxScheme/ID`
        OR `TaxTotal`
        OR `TaxTotal/TaxSubtotal`
        OR `TaxTotal/TaxSubtotal/TaxCategory`
        OR `TaxTotal/TaxSubtotal/TaxCategory/TaxScheme`
        OR `TaxTotal/TaxSubtotal/TaxCategory/TaxScheme/ID`
        OR `LegalMonetaryTotal`.
        " nothing to take over; the network of a card and the tax scheme VAT have no field

      WHEN `CustomizationID`.
        ms_invoice-specification_id = lv_value.
      WHEN `ProfileID`.
        ms_invoice-business_process = lv_value.
      WHEN `ID`.
        ms_invoice-number = lv_value.
      WHEN `IssueDate`.
        IF closing = abap_true.
          ms_invoice-issue_date = to_date( ).
        ENDIF.
      WHEN `DueDate` OR `PaymentMeans/PaymentDueDate`.
        IF closing = abap_true.
          ms_invoice-due_date = to_date( ).
        ENDIF.
      WHEN `InvoiceTypeCode` OR `CreditNoteTypeCode`.
        ms_invoice-type_code = lv_value.
        " BR-CL-01 has a list for each root, 81 is in both; a code of neither list is a
        " finding of the rules
        temp6 = boolc( path = `CreditNoteTypeCode` ).
        temp2 = boolc( c_credit_codes CS | { lv_value } | ).
        IF     closing = abap_true AND lv_value <> `81`
           AND zabapdoc_cl_adoc_einv_code=>exists( list = zabapdoc_cl_adoc_einv_code=>list-document_type
                                                   code = lv_value ) = abap_true
           AND temp6 <> temp2.
          found( rule = `BR-CL-01`
                 term = `BT-3`
                 text = |The document type { lv_value } is not one of the element { path }.| ).
        ENDIF.
      WHEN `Note`.
        " #code#text: the subject code in front of the text - a code of UNTDID 4451; any
        " other word between two hashes is part of the text
        IF closing = abap_true.
          CLEAR temp66.
          temp66-text = lv_value.
          ls_note = temp66.
          IF strlen( lv_value ) > 2 AND lv_value(1) = `#`.
            lv_end = find( val = lv_value sub = `#` off = 1 ).
            IF lv_end > 1 AND zabapdoc_cl_adoc_einv_code=>exists(
                                  list = zabapdoc_cl_adoc_einv_code=>list-note_subject
                                  code = substring( val = lv_value off = 1 len = lv_end - 1 ) ) = abap_true.
              ls_note-subject_code = substring( val = lv_value off = 1 len = lv_end - 1 ).
              ls_note-text = substring( val = lv_value off = lv_end + 1 ).
            ENDIF.
          ENDIF.
          INSERT ls_note INTO TABLE ms_invoice-t_note.
        ENDIF.
      WHEN `TaxPointDate`.
        IF closing = abap_true.
          ms_invoice-tax_point_date = to_date( ).
        ENDIF.
      WHEN `DocumentCurrencyCode`.
        ms_invoice-currency = lv_value.
      WHEN `TaxCurrencyCode`.
        ms_invoice-tax_currency = lv_value.
      WHEN `AccountingCost`.
        ms_invoice-accounting_ref = lv_value.
      WHEN `BuyerReference`.
        ms_invoice-buyer_reference = lv_value.
      WHEN `InvoicePeriod/StartDate`.
        IF closing = abap_true.
          ms_invoice-period_start = to_date( ).
        ENDIF.
      WHEN `InvoicePeriod/EndDate`.
        IF closing = abap_true.
          ms_invoice-period_end = to_date( ).
        ENDIF.
      WHEN `InvoicePeriod/DescriptionCode`.
        IF closing = abap_true.
          ms_invoice-tax_point_code = tax_point_code_cii( lv_value ).
        ENDIF.

      WHEN `OrderReference/ID`.
        " NA: there is a sales order only
        IF lv_value <> `NA`.
          temp67 = lv_value.
        ELSE.
          CLEAR temp67.
        ENDIF.
        ms_invoice-order_ref = temp67.
      WHEN `OrderReference/SalesOrderID`.
        ms_invoice-sales_order_ref = lv_value.
      WHEN `BillingReference/InvoiceDocumentReference/ID`.
        IF closing = abap_true.
          temp69 = sy-tabix.
          READ TABLE ms_invoice-t_preceding INDEX lv_preceding ASSIGNING <temp68>.
          sy-tabix = temp69.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp68>-number = lv_value.
        ENDIF.
      WHEN `BillingReference/InvoiceDocumentReference/IssueDate`.
        IF closing = abap_true.
          temp71 = sy-tabix.
          READ TABLE ms_invoice-t_preceding INDEX lv_preceding ASSIGNING <temp70>.
          sy-tabix = temp71.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp70>-issue_date = to_date( ).
        ENDIF.
      WHEN `DespatchDocumentReference/ID`.
        ms_invoice-despatch_advice_ref = lv_value.
      WHEN `ReceiptDocumentReference/ID`.
        ms_invoice-receiving_advice_ref = lv_value.
      WHEN `OriginatorDocumentReference/ID`.
        ms_invoice-tender_ref = lv_value.
      WHEN `ContractDocumentReference/ID`.
        ms_invoice-contract_ref = lv_value.
      WHEN `ProjectReference/ID`.
        ms_invoice-project_ref = lv_value.

      WHEN `AdditionalDocumentReference`.
        IF closing = abap_true.
          CASE mv_doc_type.
            WHEN `` OR `916`.
              INSERT ms_document INTO TABLE ms_invoice-t_attachment.
            WHEN `130`.
              CLEAR ms_invoice-object_id.
              ms_invoice-object_id-id = ms_document-id.
              ms_invoice-object_id-scheme = mv_doc_scheme.
            WHEN `50`.
              ms_invoice-project_ref = ms_document-id.
            WHEN OTHERS.
              temp72 = |/{ mv_root }/{ path } { mv_doc_type }|.
              INSERT temp72 INTO TABLE gt_skipped.
          ENDCASE.
        ENDIF.
      WHEN `AdditionalDocumentReference/ID`.
        IF closing = abap_true.
          ms_document-id = lv_value.
          mv_doc_scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `AdditionalDocumentReference/DocumentTypeCode`.
        IF closing = abap_true.
          temp73 = lv_value.
        ELSE.
          temp73 = mv_doc_type.
        ENDIF.
        mv_doc_type = temp73.
      WHEN `AdditionalDocumentReference/DocumentDescription`.
        IF closing = abap_true.
          temp74 = lv_value.
        ELSE.
          temp74 = ms_document-description.
        ENDIF.
        ms_document-description = temp74.
      WHEN `AdditionalDocumentReference/Attachment/EmbeddedDocumentBinaryObject`.
        IF closing = abap_true.
          ms_document-mime_code = attr( `mimeCode` ).
          ms_document-filename  = attr( `filename` ).
          ms_document-content   = zabapdoc_cl_adoc_einv_context=>conv_decode_x_base64( condense( lv_value ) ).
        ENDIF.
      WHEN `AdditionalDocumentReference/Attachment/ExternalReference/URI`.
        IF closing = abap_true.
          temp75 = lv_value.
        ELSE.
          temp75 = ms_document-uri.
        ENDIF.
        ms_document-uri = temp75.

      WHEN `Delivery/ActualDeliveryDate`.
        IF closing = abap_true.
          ms_invoice-delivery-date = to_date( ).
        ENDIF.
      WHEN `Delivery/DeliveryLocation/ID`.
        IF closing = abap_true.
          CLEAR ms_invoice-delivery-location_id.
          ms_invoice-delivery-location_id-id = lv_value.
          ms_invoice-delivery-location_id-scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `Delivery/DeliveryLocation/Address`.
        " the fields are taken over by address_element( )
      WHEN `Delivery/DeliveryParty/PartyName/Name`.
        ms_invoice-delivery-party_name = lv_value.

      WHEN `PaymentMeans/PaymentMeansCode`.
        IF closing = abap_true.
          means_read( lv_value ).
        ENDIF.
      WHEN `PaymentMeans/PaymentID`.
        IF closing = abap_true.
          remittance_read( lv_value ).
        ENDIF.
      WHEN `PaymentMeans/CardAccount/PrimaryAccountNumberID`.
        IF closing = abap_true.
          temp76 = lv_value.
        ELSE.
          temp76 = ms_invoice-payment-card-number.
        ENDIF.
        ms_invoice-payment-card-number = temp76.
      WHEN `PaymentMeans/CardAccount/HolderName`.
        IF closing = abap_true.
          temp77 = lv_value.
        ELSE.
          temp77 = ms_invoice-payment-card-holder.
        ENDIF.
        ms_invoice-payment-card-holder = temp77.
      WHEN `PaymentMeans/PayeeFinancialAccount/ID`.
        IF closing = abap_true.
          mr_account->id = lv_value.
        ENDIF.
      WHEN `PaymentMeans/PayeeFinancialAccount/Name`.
        IF closing = abap_true.
          mr_account->name = lv_value.
        ENDIF.
      WHEN `PaymentMeans/PayeeFinancialAccount/FinancialInstitutionBranch/ID`.
        IF closing = abap_true.
          mr_account->provider_id = lv_value.
        ENDIF.
      WHEN `PaymentMeans/PaymentMandate/ID`.
        IF closing = abap_true.
          temp78 = lv_value.
        ELSE.
          temp78 = ms_invoice-payment-mandate-id.
        ENDIF.
        ms_invoice-payment-mandate-id = temp78.
      WHEN `PaymentMeans/PaymentMandate/PayerFinancialAccount/ID`.
        IF closing = abap_true.
          temp79 = lv_value.
        ELSE.
          temp79 = ms_invoice-payment-mandate-debited_account.
        ENDIF.
        ms_invoice-payment-mandate-debited_account = temp79.
      WHEN `PaymentTerms/Note`.
        IF closing = abap_true.
          ms_invoice-payment-terms = join( first  = ms_invoice-payment-terms
                                           second = lv_value ).
        ENDIF.

      WHEN `AllowanceCharge/ChargeIndicator`.
        IF closing = abap_true.
          temp7 = boolc( condense( lv_value ) = `true` OR condense( lv_value ) = `1` ).
          mr_charge->charge = temp7.
        ENDIF.
      WHEN `AllowanceCharge/AllowanceChargeReasonCode`.
        IF closing = abap_true.
          mr_charge->reason_code = lv_value.
        ENDIF.
      WHEN `AllowanceCharge/AllowanceChargeReason`.
        IF closing = abap_true.
          mr_charge->reason = lv_value.
        ENDIF.
      WHEN `AllowanceCharge/MultiplierFactorNumeric`.
        IF closing = abap_true.
          mr_charge->percent = to_decimal( ).
        ENDIF.
      WHEN `AllowanceCharge/Amount`.
        IF closing = abap_true.
          IF mr_charge->charge = abap_true.
            temp80 = `BR-DEC-05`.
          ELSE.
            temp80 = `BR-DEC-01`.
          ENDIF.
          IF mr_charge->charge = abap_true.
            temp24 = `BT-99`.
          ELSE.
            temp24 = `BT-92`.
          ENDIF.
          mr_charge->amount = to_amount( rule = temp80
                                         term = temp24 ).
        ENDIF.
      WHEN `AllowanceCharge/BaseAmount`.
        IF closing = abap_true.
          IF mr_charge->charge = abap_true.
            temp81 = `BR-DEC-06`.
          ELSE.
            temp81 = `BR-DEC-02`.
          ENDIF.
          IF mr_charge->charge = abap_true.
            temp25 = `BT-100`.
          ELSE.
            temp25 = `BT-93`.
          ENDIF.
          mr_charge->base_amount = to_amount( rule = temp81
                                              term = temp25 ).
        ENDIF.
      WHEN `AllowanceCharge/TaxCategory/ID`.
        IF closing = abap_true.
          mr_charge->vat_category = lv_value.
        ENDIF.
      WHEN `AllowanceCharge/TaxCategory/Percent`.
        IF closing = abap_true.
          mr_charge->vat_rate = to_decimal( ).
        ENDIF.

      WHEN `TaxTotal/TaxAmount`.
        " in the invoice currency BT-110, in the VAT accounting currency BT-111
        IF closing = abap_true.
          IF attr( `currencyID` ) IS NOT INITIAL AND attr( `currencyID` ) <> ms_invoice-currency.
            ms_invoice-totals-vat_total_tax_currency = to_amount( rule = `BR-DEC-15`
                                                                  term = `BT-111` ).
          ELSE.
            ms_invoice-totals-vat_total = to_amount( rule = `BR-DEC-13`
                                                     term = `BT-110` ).
          ENDIF.
        ENDIF.
      WHEN `TaxTotal/TaxSubtotal/TaxableAmount`.
        IF closing = abap_true.
          mr_vat->taxable_amount = to_amount( rule = `BR-DEC-19`
                                              term = `BT-116` ).
        ENDIF.
      WHEN `TaxTotal/TaxSubtotal/TaxAmount`.
        IF closing = abap_true.
          mr_vat->tax_amount = to_amount( rule = `BR-DEC-20`
                                          term = `BT-117` ).
        ENDIF.
      WHEN `TaxTotal/TaxSubtotal/TaxCategory/ID`.
        IF closing = abap_true.
          mr_vat->category = lv_value.
        ENDIF.
      WHEN `TaxTotal/TaxSubtotal/TaxCategory/Percent`.
        IF closing = abap_true.
          mr_vat->rate = to_decimal( ).
        ENDIF.
      WHEN `TaxTotal/TaxSubtotal/TaxCategory/TaxExemptionReasonCode`.
        IF closing = abap_true.
          mr_vat->exemption_code = lv_value.
        ENDIF.
      WHEN `TaxTotal/TaxSubtotal/TaxCategory/TaxExemptionReason`.
        IF closing = abap_true.
          mr_vat->exemption_reason = lv_value.
        ENDIF.

      WHEN `LegalMonetaryTotal/LineExtensionAmount`.
        IF closing = abap_true.
          ms_invoice-totals-line_total = to_amount( rule = `BR-DEC-09`
                                                    term = `BT-106` ).
        ENDIF.
      WHEN `LegalMonetaryTotal/TaxExclusiveAmount`.
        IF closing = abap_true.
          ms_invoice-totals-net_total = to_amount( rule = `BR-DEC-12`
                                                   term = `BT-109` ).
        ENDIF.
      WHEN `LegalMonetaryTotal/TaxInclusiveAmount`.
        IF closing = abap_true.
          ms_invoice-totals-gross_total = to_amount( rule = `BR-DEC-14`
                                                     term = `BT-112` ).
        ENDIF.
      WHEN `LegalMonetaryTotal/AllowanceTotalAmount`.
        IF closing = abap_true.
          ms_invoice-totals-allowance_total = to_amount( rule = `BR-DEC-10`
                                                         term = `BT-107` ).
        ENDIF.
      WHEN `LegalMonetaryTotal/ChargeTotalAmount`.
        IF closing = abap_true.
          ms_invoice-totals-charge_total = to_amount( rule = `BR-DEC-11`
                                                      term = `BT-108` ).
        ENDIF.
      WHEN `LegalMonetaryTotal/PrepaidAmount`.
        IF closing = abap_true.
          ms_invoice-totals-paid = to_amount( rule = `BR-DEC-16`
                                              term = `BT-113` ).
        ENDIF.
      WHEN `LegalMonetaryTotal/PayableRoundingAmount`.
        IF closing = abap_true.
          ms_invoice-totals-rounding = to_amount( rule = `BR-DEC-17`
                                                  term = `BT-114` ).
        ENDIF.
      WHEN `LegalMonetaryTotal/PayableAmount`.
        IF closing = abap_true.
          ms_invoice-totals-due = to_amount( rule = `BR-DEC-18`
                                             term = `BT-115` ).
        ENDIF.

      WHEN OTHERS.
        result = abap_false.
    ENDCASE.

  ENDMETHOD.

  METHOD party_element.
    DATA temp82 TYPE string.
    DATA lv_value LIKE temp82.
    DATA lv_rest TYPE string.
      DATA temp83 LIKE REF TO mr_party->address.
            DATA temp84 TYPE zabapdoc_cl_adoc_einv=>ty_s_id.
        DATA temp85 TYPE string.
        DATA temp86 TYPE string.
        DATA temp87 TYPE zabapdoc_cl_adoc_einv=>ty_s_party-name.
        DATA temp88 TYPE zabapdoc_cl_adoc_einv=>ty_s_party-legal_info.
        DATA temp89 TYPE zabapdoc_cl_adoc_einv=>ty_s_contact-name.
        DATA temp90 TYPE zabapdoc_cl_adoc_einv=>ty_s_contact-phone.
        DATA temp91 TYPE zabapdoc_cl_adoc_einv=>ty_s_contact-email.

    result = abap_true.
    IF closing = abap_true.
      temp82 = mv_text.
    ELSE.
      CLEAR temp82.
    ENDIF.
    lv_value = temp82.

    lv_rest = behind( path   = path
                            prefix = `PostalAddress` ).
    IF lv_rest IS NOT INITIAL.
      GET REFERENCE OF mr_party->address INTO temp83.
result = address_element( path    = lv_rest
                                closing = closing
                                address = temp83 ).
      RETURN.
    ENDIF.

    CASE path.
      WHEN `PartyIdentification`
        OR `PartyName`
        OR `PostalAddress`
        OR `PartyTaxScheme/TaxScheme`
        OR `PartyLegalEntity`
        OR `Contact`.
        " nothing to take over

      WHEN `EndpointID`.
        IF closing = abap_true.
          CLEAR mr_party->electronic_address.
          mr_party->electronic_address-id = lv_value.
          mr_party->electronic_address-scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `PartyIdentification/ID`.
        " the bank assigned creditor identifier (BT-90) is an identification of the scheme SEPA
        IF closing = abap_true.
          IF to_upper( attr( `schemeID` ) ) = `SEPA`.
            ms_invoice-payment-mandate-creditor_id = lv_value.
          ELSE.
            CLEAR temp84.
            temp84-id = lv_value.
            temp84-scheme = attr( `schemeID` ).
            INSERT temp84 INTO TABLE mr_party->t_id.
          ENDIF.
        ENDIF.
      WHEN `PartyName/Name`.
        IF closing = abap_true.
          IF mv_trading = abap_true.
            mr_party->trading_name = lv_value.
          ELSE.
            mr_party->name = lv_value.
          ENDIF.
        ENDIF.
      WHEN `PartyTaxScheme`.
        IF closing = abap_false.
          CLEAR: mv_company_id, mv_tax_scheme.
        ELSEIF mv_tax_scheme = `VAT`.
          mr_party->vat_id = mv_company_id.
        ELSE.
          mr_party->tax_id = mv_company_id.
        ENDIF.
      WHEN `PartyTaxScheme/CompanyID`.
        IF closing = abap_true.
          temp85 = lv_value.
        ELSE.
          temp85 = mv_company_id.
        ENDIF.
        mv_company_id = temp85.
      WHEN `PartyTaxScheme/TaxScheme/ID`.
        IF closing = abap_true.
          temp86 = to_upper( condense( lv_value ) ).
        ELSE.
          temp86 = mv_tax_scheme.
        ENDIF.
        mv_tax_scheme = temp86.
      WHEN `PartyLegalEntity/RegistrationName`.
        IF closing = abap_true.
          temp87 = lv_value.
        ELSE.
          temp87 = mr_party->name.
        ENDIF.
        mr_party->name = temp87.
      WHEN `PartyLegalEntity/CompanyID`.
        IF closing = abap_true.
          CLEAR mr_party->legal_id.
          mr_party->legal_id-id = lv_value.
          mr_party->legal_id-scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `PartyLegalEntity/CompanyLegalForm`.
        IF closing = abap_true.
          temp88 = lv_value.
        ELSE.
          temp88 = mr_party->legal_info.
        ENDIF.
        mr_party->legal_info = temp88.
      WHEN `Contact/Name`.
        IF closing = abap_true.
          temp89 = lv_value.
        ELSE.
          temp89 = mr_party->contact-name.
        ENDIF.
        mr_party->contact-name = temp89.
      WHEN `Contact/Telephone`.
        IF closing = abap_true.
          temp90 = lv_value.
        ELSE.
          temp90 = mr_party->contact-phone.
        ENDIF.
        mr_party->contact-phone = temp90.
      WHEN `Contact/ElectronicMail`.
        IF closing = abap_true.
          temp91 = lv_value.
        ELSE.
          temp91 = mr_party->contact-email.
        ENDIF.
        mr_party->contact-email = temp91.
      WHEN OTHERS.
        result = abap_false.
    ENDCASE.

  ENDMETHOD.

  METHOD address_element.

    result = abap_true.
    IF closing = abap_false.
      " the elements of an address the model has a place for, and their containers
      CASE path.
        WHEN `AddressLine` OR `AddressLine/Line` OR `Country` OR `Country/IdentificationCode`
          OR `StreetName` OR `AdditionalStreetName` OR `CityName` OR `PostalZone` OR `CountrySubentity`.
          result = abap_true.
        WHEN OTHERS.
          result = abap_false.
      ENDCASE.
      RETURN.
    ENDIF.

    CASE path.
      WHEN `StreetName`.
        address->line1 = mv_text.
      WHEN `AdditionalStreetName`.
        address->line2 = mv_text.
      WHEN `AddressLine/Line`.
        address->line3 = mv_text.
      WHEN `CityName`.
        address->city = mv_text.
      WHEN `PostalZone`.
        address->post_code = mv_text.
      WHEN `CountrySubentity`.
        address->subdivision = mv_text.
      WHEN `Country/IdentificationCode`.
        address->country = mv_text.
    ENDCASE.

  ENDMETHOD.

  METHOD line_element.
    DATA temp92 TYPE string.
    DATA lv_value LIKE temp92.
    DATA lv_class TYPE i.
    DATA lv_attribute TYPE i.
        DATA temp93 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-id.
        DATA temp94 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-note.
        DATA temp95 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-accounting_ref.
        DATA temp96 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-order_line_ref.
            DATA temp97 LIKE LINE OF gt_skipped.
        DATA temp98 TYPE string.
          DATA temp8 TYPE xsdboolean.
        DATA temp99 TYPE zabapdoc_cl_adoc_einv=>ty_s_line_allowance_charge-reason_code.
        DATA temp100 TYPE zabapdoc_cl_adoc_einv=>ty_s_line_allowance_charge-reason.
          DATA temp101 TYPE string.
          DATA temp26 TYPE string.
          DATA temp102 TYPE string.
          DATA temp27 TYPE string.
        DATA temp103 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-description.
        DATA temp104 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-name.
        DATA temp105 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-buyer_item_id.
        DATA temp106 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-seller_item_id.
        DATA temp107 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-origin_country.
          FIELD-SYMBOLS <temp28> LIKE LINE OF mr_line->t_classification.
          DATA temp29 LIKE sy-tabix.
          FIELD-SYMBOLS <temp30> LIKE LINE OF mr_line->t_classification.
          DATA temp31 LIKE sy-tabix.
          FIELD-SYMBOLS <temp32> LIKE LINE OF mr_line->t_classification.
          DATA temp33 LIKE sy-tabix.
          FIELD-SYMBOLS <temp34> LIKE LINE OF mr_line->t_classification.
          DATA temp35 LIKE sy-tabix.
        DATA temp108 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-vat_category.
          FIELD-SYMBOLS <temp109> LIKE LINE OF mr_line->t_attribute.
          DATA temp110 LIKE sy-tabix.
          FIELD-SYMBOLS <temp111> LIKE LINE OF mr_line->t_attribute.
          DATA temp112 LIKE sy-tabix.

    result = abap_true.
    IF closing = abap_true.
      temp92 = mv_text.
    ELSE.
      CLEAR temp92.
    ENDIF.
    lv_value = temp92.

    IF closing = abap_false.
      CASE path.
        WHEN `AllowanceCharge`.
          INSERT INITIAL LINE INTO TABLE mr_line->t_allowance_charge REFERENCE INTO mr_line_charge.
        WHEN `Item/CommodityClassification`.
          INSERT INITIAL LINE INTO TABLE mr_line->t_classification.
        WHEN `Item/AdditionalItemProperty`.
          INSERT INITIAL LINE INTO TABLE mr_line->t_attribute.
        WHEN `DocumentReference`.
          CLEAR: ms_document, mv_doc_type, mv_doc_scheme.
      ENDCASE.
    ENDIF.
    lv_class = lines( mr_line->t_classification ).
    lv_attribute = lines( mr_line->t_attribute ).

    CASE path.
      WHEN `InvoicePeriod`
        OR `OrderLineReference`
        OR `AllowanceCharge`
        OR `Item`
        OR `Item/BuyersItemIdentification`
        OR `Item/SellersItemIdentification`
        OR `Item/StandardItemIdentification`
        OR `Item/OriginCountry`
        OR `Item/CommodityClassification`
        OR `Item/ClassifiedTaxCategory`
        OR `Item/ClassifiedTaxCategory/TaxScheme`
        OR `Item/ClassifiedTaxCategory/TaxScheme/ID`
        OR `Item/AdditionalItemProperty`
        OR `Price`
        OR `Price/AllowanceCharge`
        OR `Price/AllowanceCharge/ChargeIndicator`.
        " nothing to take over; the allowance of a price is its discount

      WHEN `ID`.
        IF closing = abap_true.
          temp93 = lv_value.
        ELSE.
          temp93 = mr_line->id.
        ENDIF.
        mr_line->id = temp93.
      WHEN `Note`.
        IF closing = abap_true.
          temp94 = join( first = mr_line->note
second = lv_value ).
        ELSE.
          temp94 = mr_line->note.
        ENDIF.
        mr_line->note = temp94.
      WHEN `InvoicedQuantity` OR `CreditedQuantity`.
        IF closing = abap_true.
          mr_line->quantity = to_decimal( ).
          mr_line->unit     = attr( `unitCode` ).
        ENDIF.
      WHEN `LineExtensionAmount`.
        IF closing = abap_true.
          mr_line->net_amount = to_amount( rule = `BR-DEC-23`
                                           term = `BT-131` ).
        ENDIF.
      WHEN `AccountingCost`.
        IF closing = abap_true.
          temp95 = lv_value.
        ELSE.
          temp95 = mr_line->accounting_ref.
        ENDIF.
        mr_line->accounting_ref = temp95.
      WHEN `InvoicePeriod/StartDate`.
        IF closing = abap_true.
          mr_line->period_start = to_date( ).
        ENDIF.
      WHEN `InvoicePeriod/EndDate`.
        IF closing = abap_true.
          mr_line->period_end = to_date( ).
        ENDIF.
      WHEN `OrderLineReference/LineID`.
        IF closing = abap_true.
          temp96 = lv_value.
        ELSE.
          temp96 = mr_line->order_line_ref.
        ENDIF.
        mr_line->order_line_ref = temp96.
      WHEN `DocumentReference`.
        IF closing = abap_true.
          IF mv_doc_type = `130`.
            CLEAR mr_line->object_id.
            mr_line->object_id-id = ms_document-id.
            mr_line->object_id-scheme = mv_doc_scheme.
          ELSE.
            temp97 = |/{ mv_root }/{ mv_path } { mv_doc_type }|.
            INSERT temp97 INTO TABLE gt_skipped.
          ENDIF.
        ENDIF.
      WHEN `DocumentReference/ID`.
        IF closing = abap_true.
          ms_document-id = lv_value.
          mv_doc_scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `DocumentReference/DocumentTypeCode`.
        IF closing = abap_true.
          temp98 = lv_value.
        ELSE.
          temp98 = mv_doc_type.
        ENDIF.
        mv_doc_type = temp98.

      WHEN `AllowanceCharge/ChargeIndicator`.
        IF closing = abap_true.
          temp8 = boolc( condense( lv_value ) = `true` OR condense( lv_value ) = `1` ).
          mr_line_charge->charge = temp8.
        ENDIF.
      WHEN `AllowanceCharge/AllowanceChargeReasonCode`.
        IF closing = abap_true.
          temp99 = lv_value.
        ELSE.
          temp99 = mr_line_charge->reason_code.
        ENDIF.
        mr_line_charge->reason_code = temp99.
      WHEN `AllowanceCharge/AllowanceChargeReason`.
        IF closing = abap_true.
          temp100 = lv_value.
        ELSE.
          temp100 = mr_line_charge->reason.
        ENDIF.
        mr_line_charge->reason = temp100.
      WHEN `AllowanceCharge/MultiplierFactorNumeric`.
        IF closing = abap_true.
          mr_line_charge->percent = to_decimal( ).
        ENDIF.
      WHEN `AllowanceCharge/Amount`.
        IF closing = abap_true.
          IF mr_line_charge->charge = abap_true.
            temp101 = `BR-DEC-27`.
          ELSE.
            temp101 = `BR-DEC-24`.
          ENDIF.
          IF mr_line_charge->charge = abap_true.
            temp26 = `BT-141`.
          ELSE.
            temp26 = `BT-136`.
          ENDIF.
          mr_line_charge->amount = to_amount( rule = temp101
                                              term = temp26 ).
        ENDIF.
      WHEN `AllowanceCharge/BaseAmount`.
        IF closing = abap_true.
          IF mr_line_charge->charge = abap_true.
            temp102 = `BR-DEC-28`.
          ELSE.
            temp102 = `BR-DEC-25`.
          ENDIF.
          IF mr_line_charge->charge = abap_true.
            temp27 = `BT-142`.
          ELSE.
            temp27 = `BT-137`.
          ENDIF.
          mr_line_charge->base_amount = to_amount( rule = temp102
                                                   term = temp27 ).
        ENDIF.

      WHEN `Item/Description`.
        IF closing = abap_true.
          temp103 = lv_value.
        ELSE.
          temp103 = mr_line->description.
        ENDIF.
        mr_line->description = temp103.
      WHEN `Item/Name`.
        IF closing = abap_true.
          temp104 = lv_value.
        ELSE.
          temp104 = mr_line->name.
        ENDIF.
        mr_line->name = temp104.
      WHEN `Item/BuyersItemIdentification/ID`.
        IF closing = abap_true.
          temp105 = lv_value.
        ELSE.
          temp105 = mr_line->buyer_item_id.
        ENDIF.
        mr_line->buyer_item_id = temp105.
      WHEN `Item/SellersItemIdentification/ID`.
        IF closing = abap_true.
          temp106 = lv_value.
        ELSE.
          temp106 = mr_line->seller_item_id.
        ENDIF.
        mr_line->seller_item_id = temp106.
      WHEN `Item/StandardItemIdentification/ID`.
        IF closing = abap_true.
          CLEAR mr_line->standard_id.
          mr_line->standard_id-id = lv_value.
          mr_line->standard_id-scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `Item/OriginCountry/IdentificationCode`.
        IF closing = abap_true.
          temp107 = lv_value.
        ELSE.
          temp107 = mr_line->origin_country.
        ENDIF.
        mr_line->origin_country = temp107.
      WHEN `Item/CommodityClassification/ItemClassificationCode`.
        IF closing = abap_true.
          temp29 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp28>.
          sy-tabix = temp29.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          CLEAR <temp28>.
          temp31 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp30>.
          sy-tabix = temp31.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp30>-id = lv_value.
          temp33 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp32>.
          sy-tabix = temp33.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp32>-scheme = attr( `listID` ).
          temp35 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp34>.
          sy-tabix = temp35.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp34>-version = attr( `listVersionID` ).
        ENDIF.
      WHEN `Item/ClassifiedTaxCategory/ID`.
        IF closing = abap_true.
          temp108 = lv_value.
        ELSE.
          temp108 = mr_line->vat_category.
        ENDIF.
        mr_line->vat_category = temp108.
      WHEN `Item/ClassifiedTaxCategory/Percent`.
        IF closing = abap_true.
          mr_line->vat_rate = to_decimal( ).
        ENDIF.
      WHEN `Item/AdditionalItemProperty/Name`.
        IF closing = abap_true.
          temp110 = sy-tabix.
          READ TABLE mr_line->t_attribute INDEX lv_attribute ASSIGNING <temp109>.
          sy-tabix = temp110.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp109>-name = lv_value.
        ENDIF.
      WHEN `Item/AdditionalItemProperty/Value`.
        IF closing = abap_true.
          temp112 = sy-tabix.
          READ TABLE mr_line->t_attribute INDEX lv_attribute ASSIGNING <temp111>.
          sy-tabix = temp112.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp111>-value = lv_value.
        ENDIF.

      WHEN `Price/PriceAmount`.
        IF closing = abap_true.
          mr_line->net_price = to_decimal( ).
        ENDIF.
      WHEN `Price/BaseQuantity`.
        IF closing = abap_true.
          mr_line->price_base_quantity = to_decimal( ).
          mr_line->price_base_unit     = attr( `unitCode` ).
        ENDIF.
      WHEN `Price/AllowanceCharge/Amount`.
        IF closing = abap_true.
          mr_line->price_discount = to_decimal( ).
        ENDIF.
      WHEN `Price/AllowanceCharge/BaseAmount`.
        IF closing = abap_true.
          mr_line->gross_price = to_decimal( ).
        ENDIF.

      WHEN OTHERS.
        result = abap_false.
    ENDCASE.

  ENDMETHOD.


ENDCLASS.
