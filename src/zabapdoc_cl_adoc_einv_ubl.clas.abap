"! <p class="shorttext synchronized">einvoice - OASIS UBL</p>
"! The invoice of zabapdoc_cl_adoc_einv as OASIS UBL 2.1, the second syntax EN 16931
"! binds: write( ) makes an Invoice or a CreditNote of the model, read( ) the model of
"! either.
CLASS zabapdoc_cl_adoc_einv_ubl DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The namespaces of a UBL document
    CONSTANTS:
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
    "! than 2 decimals, under its rule BR-DEC-n; the path is that of the element in the XML
    "! @parameter result | the findings, in the order of the document
    CLASS-METHODS findings
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.

  PROTECTED SECTION.

  PRIVATE SECTION.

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

    "! A tax category: ID, percent (not for O), exemption, scheme VAT
    METHODS tax_category
      IMPORTING
        name             TYPE string
        category         TYPE string
        rate             TYPE zabapdoc_cl_adoc_einv=>ty_percent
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

    "! The text as a quantity, a price or a rate
    METHODS to_decimal
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_price.

    "! The text as a date YYYY-MM-DD; anything else is noted in skipped( )
    METHODS to_date
      RETURNING
        VALUE(result) TYPE d.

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
       AND ls_invoice-type_code <> zabapdoc_cl_adoc_einv=>type_codes-credit_note.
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

    DATA temp7 TYPE string.
    CASE cii.
      WHEN `5`.
        temp7 = `3`.
      WHEN `29`.
        temp7 = `35`.
      WHEN `72`.
        temp7 = `432`.
      WHEN OTHERS.
        temp7 = cii.
    ENDCASE.
    result = temp7.

  ENDMETHOD.

  METHOD tax_point_code_cii.

    DATA temp8 TYPE string.
    CASE ubl.
      WHEN `3`.
        temp8 = `5`.
      WHEN `35`.
        temp8 = `29`.
      WHEN `432`.
        temp8 = `72`.
      WHEN OTHERS.
        temp8 = ubl.
    ENDCASE.
    result = temp8.

  ENDMETHOD.

  METHOD open.

    mv_xml = |{ mv_xml }{ repeat( val = `  `
                                  occ = mv_depth ) }<{ name }{ attributes }>\n|.
    mv_depth = mv_depth + 1.

  ENDMETHOD.

  METHOD close.

    mv_depth = mv_depth - 1.
    mv_xml = |{ mv_xml }{ repeat( val = `  `
                                  occ = mv_depth ) }</{ name }>\n|.

  ENDMETHOD.

  METHOD leaf.

    IF val IS INITIAL.
      RETURN.
    ENDIF.
    mv_xml = |{ mv_xml }{ repeat( val = `  `
                                  occ = mv_depth ) }<{ name }{ attributes }>|
          && |{ zabapdoc_cl_adoc_einv_context=>c_escape_xml( val ) }</{ name }>\n|.

  ENDMETHOD.

  METHOD amount.

    DATA temp9 TYPE string.
    IF currency IS INITIAL.
      temp9 = mv_currency.
    ELSE.
      temp9 = currency.
    ENDIF.
    leaf( name       = name
          val        = |{ val }|
          attributes = attribute( name = `currencyID`
                                  val  = temp9 ) ).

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

    DATA temp10 TYPE string.
    DATA lv_root LIKE temp10.
    DATA temp11 TYPE string.
    DATA ls_note LIKE LINE OF invoice-t_note.
      DATA temp12 TYPE string.
    DATA lv_creditor LIKE invoice-payment-mandate-creditor_id.
    DATA temp13 TYPE string.
    DATA ls_charge LIKE LINE OF invoice-t_allowance_charge.
    DATA ls_line LIKE LINE OF invoice-t_line.
    IF mv_credit = abap_true.
      temp10 = `CreditNote`.
    ELSE.
      temp10 = `Invoice`.
    ENDIF.
    lv_root = temp10.

    mv_xml = |<?xml version="1.0" encoding="UTF-8"?>\n|.
    IF mv_credit = abap_true.
      temp11 = namespace-credit_note.
    ELSE.
      temp11 = namespace-invoice.
    ENDIF.
    open( name       = lv_root
          attributes = attribute( name = `xmlns`
                                  val  = temp11 )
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
        temp12 = ls_note-text.
      ELSE.
        temp12 = |#{ ls_note-subject_code }#{ ls_note-text }|.
      ENDIF.
      leaf( name = `cbc:Note`
            val  = temp12 ).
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
      temp13 = lv_creditor.
    ELSE.
      CLEAR temp13.
    ENDIF.
    party( name        = `cac:AccountingSupplierParty`
           party       = invoice-seller
           creditor_id = temp13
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
      DATA temp14 TYPE string.
    DATA ls_preceding LIKE LINE OF invoice-t_preceding.

    IF invoice-order_ref IS NOT INITIAL OR invoice-sales_order_ref IS NOT INITIAL.
      open( `cac:OrderReference` ).
      " the identifier of the order is mandatory in UBL: NA when there is a sales order only
      IF invoice-order_ref IS INITIAL.
        temp14 = `NA`.
      ELSE.
        temp14 = invoice-order_ref.
      ENDIF.
      leaf( name = `cbc:ID`
            val  = temp14 ).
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
    leaf( name = `cbc:CompanyLegalForm`
          val  = party-legal_info ).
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

    DATA ls_id LIKE LINE OF t_id.
    LOOP AT t_id INTO ls_id.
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
    " not subject to VAT: no rate
    IF category <> `O`.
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

    " one payment means per credit transfer account, the first one carries the due
    " date of a credit note, the card and the mandate
    lt_account = ls_payment-t_account.
    IF lt_account IS INITIAL.
      INSERT INITIAL LINE INTO TABLE lt_account.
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
    DATA temp15 LIKE sy-subrc.
    DATA temp16 LIKE sy-subrc.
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
      temp15 = sy-subrc.
    ENDIF.
    IF ls_totals-allowance_total IS NOT INITIAL
       OR temp15 = 0.
      amount( name = `cbc:AllowanceTotalAmount`
              val  = ls_totals-allowance_total ).
    ENDIF.
    IF NOT ( ls_totals-charge_total IS NOT INITIAL ).
      READ TABLE invoice-t_allowance_charge WITH KEY charge = abap_true TRANSPORTING NO FIELDS.
      temp16 = sy-subrc.
    ENDIF.
    IF ls_totals-charge_total IS NOT INITIAL
       OR temp16 = 0.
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

    DATA temp17 TYPE string.
    DATA lv_line LIKE temp17.
    DATA temp18 TYPE string.
    DATA ls_charge LIKE LINE OF line-t_allowance_charge.
    DATA ls_class LIKE LINE OF line-t_classification.
    DATA ls_attribute LIKE LINE OF line-t_attribute.
    IF mv_credit = abap_true.
      temp17 = `cac:CreditNoteLine`.
    ELSE.
      temp17 = `cac:InvoiceLine`.
    ENDIF.
    lv_line = temp17.

    open( lv_line ).
    leaf( name = `cbc:ID`
          val  = line-id ).
    leaf( name = `cbc:Note`
          val  = line-note ).
    IF mv_credit = abap_true.
      temp18 = `cbc:CreditedQuantity`.
    ELSE.
      temp18 = `cbc:InvoicedQuantity`.
    ENDIF.
    leaf( name       = temp18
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

    DATA temp19 TYPE string.
    DATA temp20 TYPE string.
    IF charge = abap_true.
      temp19 = `true`.
    ELSE.
      temp19 = `false`.
    ENDIF.
    leaf( name = `cbc:ChargeIndicator`
          val  = temp19 ).
    leaf( name = `cbc:AllowanceChargeReasonCode`
          val  = reason_code ).
    leaf( name = `cbc:AllowanceChargeReason`
          val  = reason ).
    IF percent IS NOT INITIAL.
      temp20 = decimal( percent ).
    ELSE.
      CLEAR temp20.
    ENDIF.
    leaf( name = `cbc:MultiplierFactorNumeric`
          val  = temp20 ).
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
            DATA temp21 LIKE LINE OF gt_skipped.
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
            temp21 = |/{ mv_root }/{ mv_path }|.
            INSERT temp21 INTO TABLE gt_skipped.
            lv_skip = lines( lt_path ).
          ENDIF.

        WHEN zabapdoc_cl_adoc_einv_context=>cs_xml_node-value.
          mv_text = mv_text && lv_value.

        WHEN zabapdoc_cl_adoc_einv_context=>cs_xml_node-close.
          IF lv_skip = 0.
            mv_path = behind( path   = concat_lines_of( table = lt_path
                                                        sep   = `/` )
                              prefix = mv_root ).
            IF mv_path IS NOT INITIAL.
              element( path = mv_path closing = abap_true ).
            ENDIF.
          ELSEIF lv_skip = lines( lt_path ).
            lv_skip = 0.
          ENDIF.
          DELETE lt_path INDEX lines( lt_path ).
          CLEAR mv_text.

        WHEN OTHERS.
          EXIT.
      ENDCASE.
    ENDDO.

  ENDMETHOD.

  METHOD behind.

    DATA lv_length TYPE i.
    lv_length = strlen( prefix ).
    IF strlen( path ) > lv_length AND substring( val = path len = lv_length + 1 ) = |{ prefix }/|.
      result = substring( val = path off = lv_length + 1 ).
    ENDIF.

  ENDMETHOD.

  METHOD join.

    DATA temp22 TYPE string.
    IF first IS INITIAL.
      temp22 = second.
    ELSEIF second IS INITIAL.
      temp22 = first.
    ELSE.
      temp22 = |{ first }\n{ second }|.
    ENDIF.
    result = temp22.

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
        DATA temp23 LIKE LINE OF gt_skipped.
    DATA lv_dot TYPE i.
      DATA temp24 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
    lv_text = condense( mv_text ).
    TRY.
        result = lv_text.
      CATCH cx_sy_conversion_error.
        temp23 = |/{ mv_root }/{ mv_path } { mv_text }|.
        INSERT temp23 INTO TABLE gt_skipped.
        RETURN.
    ENDTRY.
    " the decimals as they are written
    lv_dot = find( val = lv_text sub = `.` ).
    IF lv_dot >= 0 AND strlen( lv_text ) - lv_dot - 1 > 2.
      CLEAR temp24.
      temp24-rule = rule.
      temp24-severity = zabapdoc_cl_adoc_einv=>severity-error.
      temp24-term = term.
      temp24-path = |/{ mv_root }/{ mv_path }|.
      temp24-text = |The amount { lv_text } has more than 2 decimals.|.
      INSERT temp24 INTO TABLE gt_finding.
    ENDIF.

  ENDMETHOD.

  METHOD to_decimal.
        DATA temp25 LIKE LINE OF gt_skipped.

    TRY.
        result = condense( mv_text ).
      CATCH cx_sy_conversion_error.
        temp25 = |/{ mv_root }/{ mv_path } { mv_text }|.
        INSERT temp25 INTO TABLE gt_skipped.
    ENDTRY.

  ENDMETHOD.

  METHOD to_date.

    DATA lv_text TYPE string.
      DATA temp26 LIKE LINE OF gt_skipped.
    lv_text = condense( mv_text ).
    IF     strlen( lv_text ) = 10 AND substring( val = lv_text off = 4 len = 1 ) = `-`
       AND substring( val = lv_text off = 7 len = 1 ) = `-`
       AND replace( val = lv_text sub = `-` with = `` occ = 0 ) CO `0123456789`.
      result = replace( val = lv_text sub = `-` with = `` occ = 0 ).
    ELSE.
      temp26 = |/{ mv_root }/{ mv_path } { mv_text }|.
      INSERT temp26 INTO TABLE gt_skipped.
    ENDIF.

  ENDMETHOD.

  METHOD element.
    DATA temp27 TYPE string.
    DATA lv_value LIKE temp27.
    DATA temp28 TYPE string.
    DATA lv_line LIKE temp28.
    DATA lv_rest TYPE string.
    DATA temp29 TYPE string_table.
    DATA lt_party LIKE temp29.
    DATA lv_party LIKE LINE OF lt_party.
      DATA lv_index LIKE sy-tabix.
          DATA temp31 LIKE REF TO ms_invoice-tax_representative.
DATA temp17 LIKE REF TO ms_invoice-payee.
DATA temp35 LIKE REF TO ms_invoice-buyer.
DATA temp1 LIKE REF TO ms_invoice-seller.
DATA temp2 LIKE mr_party.
          DATA temp3 TYPE xsdboolean.
      DATA temp32 LIKE REF TO ms_invoice-delivery-address.
    DATA lv_preceding TYPE i.
          DATA temp33 TYPE zabapdoc_cl_adoc_einv=>ty_s_note.
          DATA ls_note LIKE temp33.
            DATA lv_end TYPE i.
        DATA temp34 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice-order_ref.
          FIELD-SYMBOLS <temp35> LIKE LINE OF ms_invoice-t_preceding.
          DATA temp36 LIKE sy-tabix.
          FIELD-SYMBOLS <temp37> LIKE LINE OF ms_invoice-t_preceding.
          DATA temp38 LIKE sy-tabix.
              DATA temp39 LIKE LINE OF gt_skipped.
        DATA temp40 TYPE string.
        DATA temp41 TYPE zabapdoc_cl_adoc_einv=>ty_s_attachment-description.
        DATA temp42 TYPE zabapdoc_cl_adoc_einv=>ty_s_attachment-uri.
        DATA temp43 TYPE zabapdoc_cl_adoc_einv=>ty_s_card-number.
        DATA temp44 TYPE zabapdoc_cl_adoc_einv=>ty_s_card-holder.
        DATA temp45 TYPE zabapdoc_cl_adoc_einv=>ty_s_mandate-id.
        DATA temp46 TYPE zabapdoc_cl_adoc_einv=>ty_s_mandate-debited_account.
          DATA temp4 TYPE xsdboolean.
          DATA temp47 TYPE string.
          DATA temp18 TYPE string.
          DATA temp48 TYPE string.
          DATA temp19 TYPE string.

    result = abap_true.
    IF closing = abap_true.
      temp27 = mv_text.
    ELSE.
      CLEAR temp27.
    ENDIF.
    lv_value = temp27.

    " a line
    IF mv_root = `CreditNote`.
      temp28 = `CreditNoteLine`.
    ELSE.
      temp28 = `InvoiceLine`.
    ENDIF.
    lv_line = temp28.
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
    CLEAR temp29.
    INSERT `AccountingSupplierParty/Party` INTO TABLE temp29.
    INSERT `AccountingCustomerParty/Party` INTO TABLE temp29.
    INSERT `PayeeParty` INTO TABLE temp29.
    INSERT `TaxRepresentativeParty` INTO TABLE temp29.
    lt_party = temp29.
    LOOP AT lt_party INTO lv_party.
      lv_index = sy-tabix.
      IF path = lv_party.
        IF closing = abap_false.
          GET REFERENCE OF ms_invoice-tax_representative INTO temp31.
GET REFERENCE OF ms_invoice-payee INTO temp17.
GET REFERENCE OF ms_invoice-buyer INTO temp35.
GET REFERENCE OF ms_invoice-seller INTO temp1.
CASE lv_index.
  WHEN 1.
    temp2 = temp1.
  WHEN 2.
    temp2 = temp35.
  WHEN 3.
    temp2 = temp17.
  WHEN OTHERS.
    temp2 = temp31.
ENDCASE.
mr_party = temp2.
          temp3 = boolc( lv_index <= 2 ).
          mv_trading = temp3.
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
      GET REFERENCE OF ms_invoice-delivery-address INTO temp32.
result = address_element( path    = lv_rest
                                closing = closing
                                address = temp32 ).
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
      WHEN `Note`.
        " #code#text: the subject code in front of the text
        IF closing = abap_true.
          CLEAR temp33.
          temp33-text = lv_value.
          ls_note = temp33.
          IF strlen( lv_value ) > 2 AND lv_value(1) = `#`.
            lv_end = find( val = lv_value sub = `#` off = 1 ).
            IF lv_end > 1.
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
          temp34 = lv_value.
        ELSE.
          CLEAR temp34.
        ENDIF.
        ms_invoice-order_ref = temp34.
      WHEN `OrderReference/SalesOrderID`.
        ms_invoice-sales_order_ref = lv_value.
      WHEN `BillingReference/InvoiceDocumentReference/ID`.
        IF closing = abap_true.
          temp36 = sy-tabix.
          READ TABLE ms_invoice-t_preceding INDEX lv_preceding ASSIGNING <temp35>.
          sy-tabix = temp36.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp35>-number = lv_value.
        ENDIF.
      WHEN `BillingReference/InvoiceDocumentReference/IssueDate`.
        IF closing = abap_true.
          temp38 = sy-tabix.
          READ TABLE ms_invoice-t_preceding INDEX lv_preceding ASSIGNING <temp37>.
          sy-tabix = temp38.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp37>-issue_date = to_date( ).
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
              temp39 = |/{ mv_root }/{ path } { mv_doc_type }|.
              INSERT temp39 INTO TABLE gt_skipped.
          ENDCASE.
        ENDIF.
      WHEN `AdditionalDocumentReference/ID`.
        IF closing = abap_true.
          ms_document-id = lv_value.
          mv_doc_scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `AdditionalDocumentReference/DocumentTypeCode`.
        IF closing = abap_true.
          temp40 = lv_value.
        ELSE.
          temp40 = mv_doc_type.
        ENDIF.
        mv_doc_type = temp40.
      WHEN `AdditionalDocumentReference/DocumentDescription`.
        IF closing = abap_true.
          temp41 = lv_value.
        ELSE.
          temp41 = ms_document-description.
        ENDIF.
        ms_document-description = temp41.
      WHEN `AdditionalDocumentReference/Attachment/EmbeddedDocumentBinaryObject`.
        IF closing = abap_true.
          ms_document-mime_code = attr( `mimeCode` ).
          ms_document-filename  = attr( `filename` ).
          ms_document-content   = zabapdoc_cl_adoc_einv_context=>conv_decode_x_base64( condense( lv_value ) ).
        ENDIF.
      WHEN `AdditionalDocumentReference/Attachment/ExternalReference/URI`.
        IF closing = abap_true.
          temp42 = lv_value.
        ELSE.
          temp42 = ms_document-uri.
        ENDIF.
        ms_document-uri = temp42.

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
        IF closing = abap_true AND ms_invoice-payment-means_code IS INITIAL.
          ms_invoice-payment-means_code = lv_value.
          ms_invoice-payment-means_text = attr( `name` ).
        ENDIF.
      WHEN `PaymentMeans/PaymentID`.
        IF closing = abap_true AND ms_invoice-payment-remittance IS INITIAL.
          ms_invoice-payment-remittance = lv_value.
        ENDIF.
      WHEN `PaymentMeans/CardAccount/PrimaryAccountNumberID`.
        IF closing = abap_true.
          temp43 = lv_value.
        ELSE.
          temp43 = ms_invoice-payment-card-number.
        ENDIF.
        ms_invoice-payment-card-number = temp43.
      WHEN `PaymentMeans/CardAccount/HolderName`.
        IF closing = abap_true.
          temp44 = lv_value.
        ELSE.
          temp44 = ms_invoice-payment-card-holder.
        ENDIF.
        ms_invoice-payment-card-holder = temp44.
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
          temp45 = lv_value.
        ELSE.
          temp45 = ms_invoice-payment-mandate-id.
        ENDIF.
        ms_invoice-payment-mandate-id = temp45.
      WHEN `PaymentMeans/PaymentMandate/PayerFinancialAccount/ID`.
        IF closing = abap_true.
          temp46 = lv_value.
        ELSE.
          temp46 = ms_invoice-payment-mandate-debited_account.
        ENDIF.
        ms_invoice-payment-mandate-debited_account = temp46.
      WHEN `PaymentTerms/Note`.
        IF closing = abap_true.
          ms_invoice-payment-terms = join( first  = ms_invoice-payment-terms
                                           second = lv_value ).
        ENDIF.

      WHEN `AllowanceCharge/ChargeIndicator`.
        IF closing = abap_true.
          temp4 = boolc( condense( lv_value ) = `true` OR condense( lv_value ) = `1` ).
          mr_charge->charge = temp4.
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
            temp47 = `BR-DEC-05`.
          ELSE.
            temp47 = `BR-DEC-01`.
          ENDIF.
          IF mr_charge->charge = abap_true.
            temp18 = `BT-99`.
          ELSE.
            temp18 = `BT-92`.
          ENDIF.
          mr_charge->amount = to_amount( rule = temp47
                                         term = temp18 ).
        ENDIF.
      WHEN `AllowanceCharge/BaseAmount`.
        IF closing = abap_true.
          IF mr_charge->charge = abap_true.
            temp48 = `BR-DEC-06`.
          ELSE.
            temp48 = `BR-DEC-02`.
          ENDIF.
          IF mr_charge->charge = abap_true.
            temp19 = `BT-100`.
          ELSE.
            temp19 = `BT-93`.
          ENDIF.
          mr_charge->base_amount = to_amount( rule = temp48
                                              term = temp19 ).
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
    DATA temp49 TYPE string.
    DATA lv_value LIKE temp49.
    DATA lv_rest TYPE string.
      DATA temp50 LIKE REF TO mr_party->address.
            DATA temp51 TYPE zabapdoc_cl_adoc_einv=>ty_s_id.
        DATA temp52 TYPE string.
        DATA temp53 TYPE string.
        DATA temp54 TYPE zabapdoc_cl_adoc_einv=>ty_s_party-name.
        DATA temp55 TYPE zabapdoc_cl_adoc_einv=>ty_s_party-legal_info.
        DATA temp56 TYPE zabapdoc_cl_adoc_einv=>ty_s_contact-name.
        DATA temp57 TYPE zabapdoc_cl_adoc_einv=>ty_s_contact-phone.
        DATA temp58 TYPE zabapdoc_cl_adoc_einv=>ty_s_contact-email.

    result = abap_true.
    IF closing = abap_true.
      temp49 = mv_text.
    ELSE.
      CLEAR temp49.
    ENDIF.
    lv_value = temp49.

    lv_rest = behind( path   = path
                            prefix = `PostalAddress` ).
    IF lv_rest IS NOT INITIAL.
      GET REFERENCE OF mr_party->address INTO temp50.
result = address_element( path    = lv_rest
                                closing = closing
                                address = temp50 ).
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
          IF attr( `schemeID` ) = `SEPA`.
            ms_invoice-payment-mandate-creditor_id = lv_value.
          ELSE.
            CLEAR temp51.
            temp51-id = lv_value.
            temp51-scheme = attr( `schemeID` ).
            INSERT temp51 INTO TABLE mr_party->t_id.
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
          temp52 = lv_value.
        ELSE.
          temp52 = mv_company_id.
        ENDIF.
        mv_company_id = temp52.
      WHEN `PartyTaxScheme/TaxScheme/ID`.
        IF closing = abap_true.
          temp53 = condense( lv_value ).
        ELSE.
          temp53 = mv_tax_scheme.
        ENDIF.
        mv_tax_scheme = temp53.
      WHEN `PartyLegalEntity/RegistrationName`.
        IF closing = abap_true.
          temp54 = lv_value.
        ELSE.
          temp54 = mr_party->name.
        ENDIF.
        mr_party->name = temp54.
      WHEN `PartyLegalEntity/CompanyID`.
        IF closing = abap_true.
          CLEAR mr_party->legal_id.
          mr_party->legal_id-id = lv_value.
          mr_party->legal_id-scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `PartyLegalEntity/CompanyLegalForm`.
        IF closing = abap_true.
          temp55 = lv_value.
        ELSE.
          temp55 = mr_party->legal_info.
        ENDIF.
        mr_party->legal_info = temp55.
      WHEN `Contact/Name`.
        IF closing = abap_true.
          temp56 = lv_value.
        ELSE.
          temp56 = mr_party->contact-name.
        ENDIF.
        mr_party->contact-name = temp56.
      WHEN `Contact/Telephone`.
        IF closing = abap_true.
          temp57 = lv_value.
        ELSE.
          temp57 = mr_party->contact-phone.
        ENDIF.
        mr_party->contact-phone = temp57.
      WHEN `Contact/ElectronicMail`.
        IF closing = abap_true.
          temp58 = lv_value.
        ELSE.
          temp58 = mr_party->contact-email.
        ENDIF.
        mr_party->contact-email = temp58.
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
    DATA temp59 TYPE string.
    DATA lv_value LIKE temp59.
    DATA lv_class TYPE i.
    DATA lv_attribute TYPE i.
        DATA temp60 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-id.
        DATA temp61 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-note.
        DATA temp62 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-accounting_ref.
        DATA temp63 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-order_line_ref.
            DATA temp64 LIKE LINE OF gt_skipped.
        DATA temp65 TYPE string.
          DATA temp5 TYPE xsdboolean.
        DATA temp66 TYPE zabapdoc_cl_adoc_einv=>ty_s_line_allowance_charge-reason_code.
        DATA temp67 TYPE zabapdoc_cl_adoc_einv=>ty_s_line_allowance_charge-reason.
          DATA temp68 TYPE string.
          DATA temp20 TYPE string.
          DATA temp69 TYPE string.
          DATA temp21 TYPE string.
        DATA temp70 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-description.
        DATA temp71 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-name.
        DATA temp72 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-buyer_item_id.
        DATA temp73 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-seller_item_id.
        DATA temp74 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-origin_country.
          FIELD-SYMBOLS <temp22> LIKE LINE OF mr_line->t_classification.
          DATA temp23 LIKE sy-tabix.
          FIELD-SYMBOLS <temp24> LIKE LINE OF mr_line->t_classification.
          DATA temp25 LIKE sy-tabix.
          FIELD-SYMBOLS <temp26> LIKE LINE OF mr_line->t_classification.
          DATA temp27 LIKE sy-tabix.
          FIELD-SYMBOLS <temp28> LIKE LINE OF mr_line->t_classification.
          DATA temp29 LIKE sy-tabix.
        DATA temp75 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-vat_category.
          FIELD-SYMBOLS <temp76> LIKE LINE OF mr_line->t_attribute.
          DATA temp77 LIKE sy-tabix.
          FIELD-SYMBOLS <temp78> LIKE LINE OF mr_line->t_attribute.
          DATA temp79 LIKE sy-tabix.

    result = abap_true.
    IF closing = abap_true.
      temp59 = mv_text.
    ELSE.
      CLEAR temp59.
    ENDIF.
    lv_value = temp59.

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
          temp60 = lv_value.
        ELSE.
          temp60 = mr_line->id.
        ENDIF.
        mr_line->id = temp60.
      WHEN `Note`.
        IF closing = abap_true.
          temp61 = join( first = mr_line->note
second = lv_value ).
        ELSE.
          temp61 = mr_line->note.
        ENDIF.
        mr_line->note = temp61.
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
          temp62 = lv_value.
        ELSE.
          temp62 = mr_line->accounting_ref.
        ENDIF.
        mr_line->accounting_ref = temp62.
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
          temp63 = lv_value.
        ELSE.
          temp63 = mr_line->order_line_ref.
        ENDIF.
        mr_line->order_line_ref = temp63.
      WHEN `DocumentReference`.
        IF closing = abap_true.
          IF mv_doc_type = `130`.
            CLEAR mr_line->object_id.
            mr_line->object_id-id = ms_document-id.
            mr_line->object_id-scheme = mv_doc_scheme.
          ELSE.
            temp64 = |/{ mv_root }/{ mv_path } { mv_doc_type }|.
            INSERT temp64 INTO TABLE gt_skipped.
          ENDIF.
        ENDIF.
      WHEN `DocumentReference/ID`.
        IF closing = abap_true.
          ms_document-id = lv_value.
          mv_doc_scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `DocumentReference/DocumentTypeCode`.
        IF closing = abap_true.
          temp65 = lv_value.
        ELSE.
          temp65 = mv_doc_type.
        ENDIF.
        mv_doc_type = temp65.

      WHEN `AllowanceCharge/ChargeIndicator`.
        IF closing = abap_true.
          temp5 = boolc( condense( lv_value ) = `true` OR condense( lv_value ) = `1` ).
          mr_line_charge->charge = temp5.
        ENDIF.
      WHEN `AllowanceCharge/AllowanceChargeReasonCode`.
        IF closing = abap_true.
          temp66 = lv_value.
        ELSE.
          temp66 = mr_line_charge->reason_code.
        ENDIF.
        mr_line_charge->reason_code = temp66.
      WHEN `AllowanceCharge/AllowanceChargeReason`.
        IF closing = abap_true.
          temp67 = lv_value.
        ELSE.
          temp67 = mr_line_charge->reason.
        ENDIF.
        mr_line_charge->reason = temp67.
      WHEN `AllowanceCharge/MultiplierFactorNumeric`.
        IF closing = abap_true.
          mr_line_charge->percent = to_decimal( ).
        ENDIF.
      WHEN `AllowanceCharge/Amount`.
        IF closing = abap_true.
          IF mr_line_charge->charge = abap_true.
            temp68 = `BR-DEC-27`.
          ELSE.
            temp68 = `BR-DEC-24`.
          ENDIF.
          IF mr_line_charge->charge = abap_true.
            temp20 = `BT-141`.
          ELSE.
            temp20 = `BT-136`.
          ENDIF.
          mr_line_charge->amount = to_amount( rule = temp68
                                              term = temp20 ).
        ENDIF.
      WHEN `AllowanceCharge/BaseAmount`.
        IF closing = abap_true.
          IF mr_line_charge->charge = abap_true.
            temp69 = `BR-DEC-28`.
          ELSE.
            temp69 = `BR-DEC-25`.
          ENDIF.
          IF mr_line_charge->charge = abap_true.
            temp21 = `BT-142`.
          ELSE.
            temp21 = `BT-137`.
          ENDIF.
          mr_line_charge->base_amount = to_amount( rule = temp69
                                                   term = temp21 ).
        ENDIF.

      WHEN `Item/Description`.
        IF closing = abap_true.
          temp70 = lv_value.
        ELSE.
          temp70 = mr_line->description.
        ENDIF.
        mr_line->description = temp70.
      WHEN `Item/Name`.
        IF closing = abap_true.
          temp71 = lv_value.
        ELSE.
          temp71 = mr_line->name.
        ENDIF.
        mr_line->name = temp71.
      WHEN `Item/BuyersItemIdentification/ID`.
        IF closing = abap_true.
          temp72 = lv_value.
        ELSE.
          temp72 = mr_line->buyer_item_id.
        ENDIF.
        mr_line->buyer_item_id = temp72.
      WHEN `Item/SellersItemIdentification/ID`.
        IF closing = abap_true.
          temp73 = lv_value.
        ELSE.
          temp73 = mr_line->seller_item_id.
        ENDIF.
        mr_line->seller_item_id = temp73.
      WHEN `Item/StandardItemIdentification/ID`.
        IF closing = abap_true.
          CLEAR mr_line->standard_id.
          mr_line->standard_id-id = lv_value.
          mr_line->standard_id-scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `Item/OriginCountry/IdentificationCode`.
        IF closing = abap_true.
          temp74 = lv_value.
        ELSE.
          temp74 = mr_line->origin_country.
        ENDIF.
        mr_line->origin_country = temp74.
      WHEN `Item/CommodityClassification/ItemClassificationCode`.
        IF closing = abap_true.
          temp23 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp22>.
          sy-tabix = temp23.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          CLEAR <temp22>.
          temp25 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp24>.
          sy-tabix = temp25.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp24>-id = lv_value.
          temp27 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp26>.
          sy-tabix = temp27.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp26>-scheme = attr( `listID` ).
          temp29 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp28>.
          sy-tabix = temp29.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp28>-version = attr( `listVersionID` ).
        ENDIF.
      WHEN `Item/ClassifiedTaxCategory/ID`.
        IF closing = abap_true.
          temp75 = lv_value.
        ELSE.
          temp75 = mr_line->vat_category.
        ENDIF.
        mr_line->vat_category = temp75.
      WHEN `Item/ClassifiedTaxCategory/Percent`.
        IF closing = abap_true.
          mr_line->vat_rate = to_decimal( ).
        ENDIF.
      WHEN `Item/AdditionalItemProperty/Name`.
        IF closing = abap_true.
          temp77 = sy-tabix.
          READ TABLE mr_line->t_attribute INDEX lv_attribute ASSIGNING <temp76>.
          sy-tabix = temp77.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp76>-name = lv_value.
        ENDIF.
      WHEN `Item/AdditionalItemProperty/Value`.
        IF closing = abap_true.
          temp79 = sy-tabix.
          READ TABLE mr_line->t_attribute INDEX lv_attribute ASSIGNING <temp78>.
          sy-tabix = temp79.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp78>-value = lv_value.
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
