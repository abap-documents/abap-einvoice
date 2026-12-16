"! <p class="shorttext synchronized">einvoice - OASIS UBL</p>
"! The invoice of zabaputil_cl_util_einv as OASIS UBL 2.1, the second syntax EN 16931
"! binds: write( ) makes an Invoice or a CreditNote of the model.
CLASS zabaputil_cl_util_einv_ubl DEFINITION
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
    "! @parameter profile | zabaputil_cl_util_einv=&gt;profiles-en16931 or -xrechnung; the profiles of ZUGFeRD do not exist in UBL
    "! @parameter result  | the XML, UTF-8
    "! @raising zabaputil_cx_util_einv_error | the profile or the document type is not supported
    CLASS-METHODS write
      IMPORTING
        invoice       TYPE zabaputil_cl_util_einv=>ty_s_invoice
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
        val      TYPE zabaputil_cl_util_einv=>ty_amount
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
        invoice TYPE zabaputil_cl_util_einv=>ty_s_invoice
        profile TYPE string.

    "! The document references: order, preceding invoices, despatch, receipt, contract,
    "! tender, attachments, invoiced object and project, in the order of the schema
    METHODS references
      IMPORTING
        invoice TYPE zabaputil_cl_util_einv=>ty_s_invoice.

    METHODS reference
      IMPORTING
        name TYPE string
        id   TYPE string.

    "! The additional document references: attachments, BT-18, for a credit note BT-11
    METHODS additional
      IMPORTING
        invoice TYPE zabaputil_cl_util_einv=>ty_s_invoice.

    "! A party: seller, buyer
    METHODS party
      IMPORTING
        name        TYPE string
        party       TYPE zabaputil_cl_util_einv=>ty_s_party
        creditor_id TYPE string OPTIONAL
        seller      TYPE abap_bool DEFAULT abap_false.

    METHODS identifications
      IMPORTING
        t_id        TYPE zabaputil_cl_util_einv=>ty_t_id
        creditor_id TYPE string OPTIONAL.

    METHODS address
      IMPORTING
        name    TYPE string
        address TYPE zabaputil_cl_util_einv=>ty_s_address.

    METHODS tax_scheme
      IMPORTING
        company_id TYPE string
        scheme     TYPE string.

    "! A tax category: ID, percent (not for O), exemption, scheme VAT
    METHODS tax_category
      IMPORTING
        name             TYPE string
        category         TYPE string
        rate             TYPE zabaputil_cl_util_einv=>ty_percent
        exemption_code   TYPE string OPTIONAL
        exemption_reason TYPE string OPTIONAL.

    METHODS delivery
      IMPORTING
        invoice TYPE zabaputil_cl_util_einv=>ty_s_invoice.

    METHODS payment
      IMPORTING
        invoice TYPE zabaputil_cl_util_einv=>ty_s_invoice.

    METHODS totals
      IMPORTING
        invoice TYPE zabaputil_cl_util_einv=>ty_s_invoice.

    METHODS line
      IMPORTING
        line TYPE zabaputil_cl_util_einv=>ty_s_line.

    "! An allowance or a charge: indicator, reason code, reason, percentage, amount, base
    METHODS allowance_charge
      IMPORTING
        charge      TYPE abap_bool
        reason_code TYPE string
        reason      TYPE string
        percent     TYPE zabaputil_cl_util_einv=>ty_percent
        amount      TYPE zabaputil_cl_util_einv=>ty_amount
        base_amount TYPE zabaputil_cl_util_einv=>ty_amount.

ENDCLASS.


CLASS zabaputil_cl_util_einv_ubl IMPLEMENTATION.

  METHOD write.

    DATA(lv_profile) = to_upper( profile ).
    IF lv_profile <> zabaputil_cl_util_einv=>profiles-en16931 AND lv_profile <> zabaputil_cl_util_einv=>profiles-xrechnung.
      RAISE EXCEPTION TYPE zabaputil_cx_util_einv_error
        EXPORTING
          val = |Profile { profile } does not exist in UBL|.
    ENDIF.
    DATA(lv_guideline) = zabaputil_cl_util_einv_cii=>guideline_id( lv_profile ).

    DATA(ls_invoice) = invoice.
    IF ls_invoice-type_code IS INITIAL.
      ls_invoice-type_code = zabaputil_cl_util_einv=>type_codes-invoice.
    ENDIF.
    IF     ls_invoice-type_code <> zabaputil_cl_util_einv=>type_codes-invoice
       AND ls_invoice-type_code <> zabaputil_cl_util_einv=>type_codes-credit_note.
      RAISE EXCEPTION TYPE zabaputil_cx_util_einv_error
        EXPORTING
          val = |Document type { ls_invoice-type_code } is not supported|.
    ENDIF.
    IF ls_invoice-business_process IS INITIAL AND lv_profile = zabaputil_cl_util_einv=>profiles-xrechnung.
      ls_invoice-business_process = zabaputil_cl_util_einv_cii=>business_process_xrechnung.
    ENDIF.

    DATA(lo_writer) = NEW zabaputil_cl_util_einv_ubl( ).
    lo_writer->mv_currency = ls_invoice-currency.
    lo_writer->mv_credit = xsdbool( ls_invoice-type_code = zabaputil_cl_util_einv=>type_codes-credit_note ).
    lo_writer->document( invoice = ls_invoice
                         profile = lv_guideline ).

    result = zabaputil_cl_util_einv_context=>conv_get_xstring_by_string( lo_writer->mv_xml ).

  ENDMETHOD.

  METHOD tax_point_code_ubl.

    result = SWITCH #( cii WHEN `5` THEN `3` WHEN `29` THEN `35` WHEN `72` THEN `432` ELSE cii ).

  ENDMETHOD.

  METHOD tax_point_code_cii.

    result = SWITCH #( ubl WHEN `3` THEN `5` WHEN `35` THEN `29` WHEN `432` THEN `72` ELSE ubl ).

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
          && |{ zabaputil_cl_util_einv_context=>c_escape_xml( val ) }</{ name }>\n|.

  ENDMETHOD.

  METHOD amount.

    leaf( name       = name
          val        = |{ val }|
          attributes = attribute( name = `currencyID`
                                  val  = COND #( WHEN currency IS INITIAL THEN mv_currency ELSE currency ) ) ).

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
    result = | { name }="{ zabaputil_cl_util_einv_context=>c_escape_xml( val ) }"|.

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

    DATA(lv_root) = COND string( WHEN mv_credit = abap_true THEN `CreditNote` ELSE `Invoice` ).

    mv_xml = |<?xml version="1.0" encoding="UTF-8"?>\n|.
    open( name       = lv_root
          attributes = attribute( name = `xmlns`
                                  val  = COND #( WHEN mv_credit = abap_true
                                                 THEN namespace-credit_note
                                                 ELSE namespace-invoice ) )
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
    LOOP AT invoice-t_note INTO DATA(ls_note).
      leaf( name = `cbc:Note`
            val  = COND #( WHEN ls_note-subject_code IS INITIAL THEN ls_note-text
                           ELSE |#{ ls_note-subject_code }#{ ls_note-text }| ) ).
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
    DATA(lv_creditor) = invoice-payment-mandate-creditor_id.
    party( name        = `cac:AccountingSupplierParty`
           party       = invoice-seller
           creditor_id = COND #( WHEN invoice-payee IS INITIAL THEN lv_creditor )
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

    LOOP AT invoice-t_allowance_charge INTO DATA(ls_charge).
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

    LOOP AT invoice-t_line INTO DATA(ls_line).
      line( ls_line ).
    ENDLOOP.

    close( lv_root ).

  ENDMETHOD.

  METHOD references.

    IF invoice-order_ref IS NOT INITIAL OR invoice-sales_order_ref IS NOT INITIAL.
      open( `cac:OrderReference` ).
      " the identifier of the order is mandatory in UBL: NA when there is a sales order only
      leaf( name = `cbc:ID`
            val  = COND #( WHEN invoice-order_ref IS INITIAL THEN `NA` ELSE invoice-order_ref ) ).
      leaf( name = `cbc:SalesOrderID`
            val  = invoice-sales_order_ref ).
      close( `cac:OrderReference` ).
    ENDIF.
    LOOP AT invoice-t_preceding INTO DATA(ls_preceding).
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

    LOOP AT invoice-t_attachment INTO DATA(ls_attachment).
      open( `cac:AdditionalDocumentReference` ).
      leaf( name = `cbc:ID`
            val  = ls_attachment-id ).
      leaf( name = `cbc:DocumentDescription`
            val  = ls_attachment-description ).
      IF ls_attachment-content IS NOT INITIAL OR ls_attachment-uri IS NOT INITIAL.
        open( `cac:Attachment` ).
        IF ls_attachment-content IS NOT INITIAL.
          leaf( name       = `cbc:EmbeddedDocumentBinaryObject`
                val        = zabaputil_cl_util_einv_context=>conv_encode_x_base64( ls_attachment-content )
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

    LOOP AT t_id INTO DATA(ls_id).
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

    DATA(ls_delivery) = invoice-delivery.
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

    DATA(ls_payment) = invoice-payment.

    " one payment means per credit transfer account, the first one carries the due
    " date of a credit note, the card and the mandate
    DATA(lt_account) = ls_payment-t_account.
    IF lt_account IS INITIAL.
      INSERT INITIAL LINE INTO TABLE lt_account.
    ENDIF.
    IF ls_payment-means_code IS NOT INITIAL.
      DATA(lv_first) = abap_true.
      LOOP AT lt_account INTO DATA(ls_account).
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

    DATA(ls_totals) = invoice-totals.

    open( `cac:TaxTotal` ).
    amount( name = `cbc:TaxAmount`
            val  = ls_totals-vat_total ).
    LOOP AT invoice-t_vat INTO DATA(ls_vat).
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
    IF ls_totals-allowance_total IS NOT INITIAL
       OR line_exists( invoice-t_allowance_charge[ charge = abap_false ] ).
      amount( name = `cbc:AllowanceTotalAmount`
              val  = ls_totals-allowance_total ).
    ENDIF.
    IF ls_totals-charge_total IS NOT INITIAL
       OR line_exists( invoice-t_allowance_charge[ charge = abap_true ] ).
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

    DATA(lv_line) = COND string( WHEN mv_credit = abap_true THEN `cac:CreditNoteLine` ELSE `cac:InvoiceLine` ).

    open( lv_line ).
    leaf( name = `cbc:ID`
          val  = line-id ).
    leaf( name = `cbc:Note`
          val  = line-note ).
    leaf( name       = COND #( WHEN mv_credit = abap_true THEN `cbc:CreditedQuantity` ELSE `cbc:InvoicedQuantity` )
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
    LOOP AT line-t_allowance_charge INTO DATA(ls_charge).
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
    LOOP AT line-t_classification INTO DATA(ls_class).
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
    LOOP AT line-t_attribute INTO DATA(ls_attribute).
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

    leaf( name = `cbc:ChargeIndicator`
          val  = COND #( WHEN charge = abap_true THEN `true` ELSE `false` ) ).
    leaf( name = `cbc:AllowanceChargeReasonCode`
          val  = reason_code ).
    leaf( name = `cbc:AllowanceChargeReason`
          val  = reason ).
    leaf( name = `cbc:MultiplierFactorNumeric`
          val  = COND #( WHEN percent IS NOT INITIAL THEN decimal( percent ) ) ).
    amount( name = `cbc:Amount`
            val  = amount ).
    IF base_amount IS NOT INITIAL.
      amount( name = `cbc:BaseAmount`
              val  = base_amount ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
