"! <p class="shorttext synchronized">einvoice - UN/CEFACT CII</p>
"! The invoice of zabaputil_cl_util_einv as UN/CEFACT Cross Industry Invoice (D16B, the
"! syntax EN 16931 binds): write( ) makes the XML of the model.
CLASS zabaputil_cl_util_einv_cii DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The namespaces of a CII document
    CONSTANTS:
      BEGIN OF namespace,
        "! The root, prefix rsm
        rsm TYPE string VALUE `urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100`,
        "! The aggregates, prefix ram
        ram TYPE string VALUE `urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100`,
        "! The qualified data types, prefix qdt
        qdt TYPE string VALUE `urn:un:unece:uncefact:data:standard:QualifiedDataType:100`,
        "! The unqualified data types, prefix udt
        udt TYPE string VALUE `urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100`,
      END OF namespace.

    "! The specification identifiers (BT-24) of the profiles
    CONSTANTS:
      BEGIN OF guideline,
        "! EN 16931
        en16931   TYPE string VALUE `urn:cen.eu:en16931:2017`,
        "! XRechnung 3.0
        xrechnung TYPE string VALUE `urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0`,
      END OF guideline.

    "! The business process (BT-23) the profile XRECHNUNG writes when the invoice has none
    CONSTANTS business_process_xrechnung TYPE string VALUE `urn:fdc:peppol.eu:2017:poacc:billing:01:1.0`.

    "! The invoice as CII XML. Empty optional fields write no element; amounts are
    "! written with 2 decimals and a dot, quantities, prices and rates without
    "! trailing zeros, dates in the format 102 (YYYYMMDD).
    "! The profile XRECHNUNG writes business_process_xrechnung as BT-23 when the invoice
    "! has no business process: XRechnung asks for one.
    "! @parameter invoice | the invoice; an empty type code is written as 380
    "! @parameter profile | zabaputil_cl_util_einv=&gt;profiles-en16931 or -xrechnung
    "! @parameter result  | the XML, UTF-8
    "! @raising zabaputil_cx_util_einv_error | the profile or the document type is not supported
    CLASS-METHODS write
      IMPORTING
        invoice       TYPE zabaputil_cl_util_einv=>ty_s_invoice
        profile       TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    "! The specification identifier (BT-24) a profile writes
    "! @parameter profile | zabaputil_cl_util_einv=&gt;profiles-en16931 or -xrechnung
    "! @parameter result  | the identifier
    "! @raising zabaputil_cx_util_einv_error | the profile is not supported
    CLASS-METHODS guideline_id
      IMPORTING
        profile       TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! The XML written so far
    DATA mv_xml   TYPE string.
    "! The depth of the next element
    DATA mv_depth TYPE i.

    "! An element with children opens
    METHODS open
      IMPORTING
        name       TYPE string
        attributes TYPE string OPTIONAL.

    "! An element with children closes
    METHODS close
      IMPORTING
        name TYPE string.

    "! An element with a text - nothing when the text is empty
    METHODS leaf
      IMPORTING
        name       TYPE string
        val        TYPE string
        attributes TYPE string OPTIONAL.

    "! A date as udt:DateTimeString in the format 102 under the element name
    METHODS date_time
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

    "! An amount: 2 decimals, a dot, the sign in front
    CLASS-METHODS amount
      IMPORTING
        val           TYPE zabaputil_cl_util_einv=>ty_amount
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

    METHODS line
      IMPORTING
        line TYPE zabaputil_cl_util_einv=>ty_s_line.

    METHODS agreement
      IMPORTING
        invoice TYPE zabaputil_cl_util_einv=>ty_s_invoice.

    METHODS delivery
      IMPORTING
        invoice TYPE zabaputil_cl_util_einv=>ty_s_invoice.

    METHODS settlement
      IMPORTING
        invoice TYPE zabaputil_cl_util_einv=>ty_s_invoice.

    "! A trade party: the identifiers, name, legal organization, contact, address,
    "! electronic address and tax registrations
    METHODS party
      IMPORTING
        name  TYPE string
        party TYPE zabaputil_cl_util_einv=>ty_s_party.

    METHODS identifiers
      IMPORTING
        t_id TYPE zabaputil_cl_util_einv=>ty_t_id.

    METHODS address
      IMPORTING
        address TYPE zabaputil_cl_util_einv=>ty_s_address.

    "! A referenced document with only its identifier, when there is one
    METHODS reference
      IMPORTING
        name TYPE string
        id   TYPE string.

    "! The VAT of a line, an allowance or a charge: type, category, rate
    METHODS category_tax
      IMPORTING
        name     TYPE string
        category TYPE string
        rate     TYPE zabaputil_cl_util_einv=>ty_percent.

ENDCLASS.


CLASS zabaputil_cl_util_einv_cii IMPLEMENTATION.

  METHOD write.

    DATA(lv_profile) = guideline_id( profile ).

    DATA(lv_type_code) = COND string( WHEN invoice-type_code IS INITIAL
                                      THEN zabaputil_cl_util_einv=>type_codes-invoice
                                      ELSE invoice-type_code ).
    IF     lv_type_code <> zabaputil_cl_util_einv=>type_codes-invoice
       AND lv_type_code <> zabaputil_cl_util_einv=>type_codes-credit_note.
      RAISE EXCEPTION TYPE zabaputil_cx_util_einv_error
        EXPORTING
          val = |Document type { lv_type_code } is not supported|.
    ENDIF.

    DATA(lo_writer) = NEW zabaputil_cl_util_einv_cii( ).
    DATA(ls_invoice) = invoice.
    ls_invoice-type_code = lv_type_code.
    IF ls_invoice-business_process IS INITIAL AND lv_profile = guideline-xrechnung.
      ls_invoice-business_process = business_process_xrechnung.
    ENDIF.
    lo_writer->document( invoice = ls_invoice
                         profile = lv_profile ).

    result = zabaputil_cl_util_einv_context=>conv_get_xstring_by_string( lo_writer->mv_xml ).

  ENDMETHOD.

  METHOD guideline_id.

    CASE to_upper( profile ).
      WHEN zabaputil_cl_util_einv=>profiles-en16931.
        result = guideline-en16931.
      WHEN zabaputil_cl_util_einv=>profiles-xrechnung.
        result = guideline-xrechnung.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE zabaputil_cx_util_einv_error
          EXPORTING
            val = |Profile { profile } is not supported in CII|.
    ENDCASE.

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

  METHOD date_time.

    IF val IS INITIAL.
      RETURN.
    ENDIF.
    open( name ).
    leaf( name       = `udt:DateTimeString`
          val        = |{ val }|
          attributes = ` format="102"` ).
    close( name ).

  ENDMETHOD.

  METHOD attribute.

    IF val IS INITIAL.
      RETURN.
    ENDIF.
    result = | { name }="{ zabaputil_cl_util_einv_context=>c_escape_xml( val ) }"|.

  ENDMETHOD.

  METHOD amount.

    result = |{ val }|.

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

    mv_xml = |<?xml version="1.0" encoding="UTF-8"?>\n|.
    open( name       = `rsm:CrossIndustryInvoice`
          attributes = attribute( name = `xmlns:rsm`
                                  val  = namespace-rsm )
                    && attribute( name = `xmlns:ram`
                                  val  = namespace-ram )
                    && attribute( name = `xmlns:qdt`
                                  val  = namespace-qdt )
                    && attribute( name = `xmlns:udt`
                                  val  = namespace-udt ) ).

    open( `rsm:ExchangedDocumentContext` ).
    IF invoice-business_process IS NOT INITIAL.
      open( `ram:BusinessProcessSpecifiedDocumentContextParameter` ).
      leaf( name = `ram:ID`
            val  = invoice-business_process ).
      close( `ram:BusinessProcessSpecifiedDocumentContextParameter` ).
    ENDIF.
    open( `ram:GuidelineSpecifiedDocumentContextParameter` ).
    leaf( name = `ram:ID`
          val  = profile ).
    close( `ram:GuidelineSpecifiedDocumentContextParameter` ).
    close( `rsm:ExchangedDocumentContext` ).

    open( `rsm:ExchangedDocument` ).
    leaf( name = `ram:ID`
          val  = invoice-number ).
    leaf( name = `ram:TypeCode`
          val  = invoice-type_code ).
    date_time( name = `ram:IssueDateTime`
               val  = invoice-issue_date ).
    LOOP AT invoice-t_note INTO DATA(ls_note).
      open( `ram:IncludedNote` ).
      leaf( name = `ram:Content`
            val  = ls_note-text ).
      leaf( name = `ram:SubjectCode`
            val  = ls_note-subject_code ).
      close( `ram:IncludedNote` ).
    ENDLOOP.
    close( `rsm:ExchangedDocument` ).

    open( `rsm:SupplyChainTradeTransaction` ).
    LOOP AT invoice-t_line INTO DATA(ls_line).
      line( ls_line ).
    ENDLOOP.
    agreement( invoice ).
    delivery( invoice ).
    settlement( invoice ).
    close( `rsm:SupplyChainTradeTransaction` ).

    close( `rsm:CrossIndustryInvoice` ).

  ENDMETHOD.

  METHOD line.

    open( `ram:IncludedSupplyChainTradeLineItem` ).

    open( `ram:AssociatedDocumentLineDocument` ).
    leaf( name = `ram:LineID`
          val  = line-id ).
    IF line-note IS NOT INITIAL.
      open( `ram:IncludedNote` ).
      leaf( name = `ram:Content`
            val  = line-note ).
      close( `ram:IncludedNote` ).
    ENDIF.
    close( `ram:AssociatedDocumentLineDocument` ).

    open( `ram:SpecifiedTradeProduct` ).
    leaf( name       = `ram:GlobalID`
          val        = line-standard_id-id
          attributes = attribute( name = `schemeID`
                                  val  = line-standard_id-scheme ) ).
    leaf( name = `ram:SellerAssignedID`
          val  = line-seller_item_id ).
    leaf( name = `ram:BuyerAssignedID`
          val  = line-buyer_item_id ).
    leaf( name = `ram:Name`
          val  = line-name ).
    leaf( name = `ram:Description`
          val  = line-description ).
    LOOP AT line-t_attribute INTO DATA(ls_attribute).
      open( `ram:ApplicableProductCharacteristic` ).
      leaf( name = `ram:Description`
            val  = ls_attribute-name ).
      leaf( name = `ram:Value`
            val  = ls_attribute-value ).
      close( `ram:ApplicableProductCharacteristic` ).
    ENDLOOP.
    LOOP AT line-t_classification INTO DATA(ls_class).
      open( `ram:DesignatedProductClassification` ).
      leaf( name       = `ram:ClassCode`
            val        = ls_class-id
            attributes = attribute( name = `listID`
                                    val  = ls_class-scheme )
                      && attribute( name = `listVersionID`
                                    val  = ls_class-version ) ).
      close( `ram:DesignatedProductClassification` ).
    ENDLOOP.
    IF line-origin_country IS NOT INITIAL.
      open( `ram:OriginTradeCountry` ).
      leaf( name = `ram:ID`
            val  = line-origin_country ).
      close( `ram:OriginTradeCountry` ).
    ENDIF.
    close( `ram:SpecifiedTradeProduct` ).

    DATA(lv_base_quantity) = COND string( WHEN line-price_base_quantity IS NOT INITIAL
                                          THEN decimal( line-price_base_quantity ) ).
    DATA(lv_base_unit) = attribute( name = `unitCode`
                                    val  = line-price_base_unit ).

    open( `ram:SpecifiedLineTradeAgreement` ).
    IF line-order_line_ref IS NOT INITIAL.
      open( `ram:BuyerOrderReferencedDocument` ).
      leaf( name = `ram:LineID`
            val  = line-order_line_ref ).
      close( `ram:BuyerOrderReferencedDocument` ).
    ENDIF.
    IF line-gross_price IS NOT INITIAL.
      open( `ram:GrossPriceProductTradePrice` ).
      leaf( name = `ram:ChargeAmount`
            val  = decimal( line-gross_price ) ).
      leaf( name       = `ram:BasisQuantity`
            val        = lv_base_quantity
            attributes = lv_base_unit ).
      IF line-price_discount IS NOT INITIAL.
        open( `ram:AppliedTradeAllowanceCharge` ).
        open( `ram:ChargeIndicator` ).
        leaf( name = `udt:Indicator`
              val  = `false` ).
        close( `ram:ChargeIndicator` ).
        leaf( name = `ram:ActualAmount`
              val  = decimal( line-price_discount ) ).
        close( `ram:AppliedTradeAllowanceCharge` ).
      ENDIF.
      close( `ram:GrossPriceProductTradePrice` ).
    ENDIF.
    open( `ram:NetPriceProductTradePrice` ).
    leaf( name = `ram:ChargeAmount`
          val  = decimal( line-net_price ) ).
    leaf( name       = `ram:BasisQuantity`
          val        = lv_base_quantity
          attributes = lv_base_unit ).
    close( `ram:NetPriceProductTradePrice` ).
    close( `ram:SpecifiedLineTradeAgreement` ).

    open( `ram:SpecifiedLineTradeDelivery` ).
    leaf( name       = `ram:BilledQuantity`
          val        = decimal( line-quantity )
          attributes = attribute( name = `unitCode`
                                  val  = line-unit ) ).
    close( `ram:SpecifiedLineTradeDelivery` ).

    open( `ram:SpecifiedLineTradeSettlement` ).
    category_tax( name     = `ram:ApplicableTradeTax`
                  category = line-vat_category
                  rate     = line-vat_rate ).
    IF line-period_start IS NOT INITIAL OR line-period_end IS NOT INITIAL.
      open( `ram:BillingSpecifiedPeriod` ).
      date_time( name = `ram:StartDateTime`
                 val  = line-period_start ).
      date_time( name = `ram:EndDateTime`
                 val  = line-period_end ).
      close( `ram:BillingSpecifiedPeriod` ).
    ENDIF.
    LOOP AT line-t_allowance_charge INTO DATA(ls_charge).
      open( `ram:SpecifiedTradeAllowanceCharge` ).
      open( `ram:ChargeIndicator` ).
      leaf( name = `udt:Indicator`
            val  = COND #( WHEN ls_charge-charge = abap_true THEN `true` ELSE `false` ) ).
      close( `ram:ChargeIndicator` ).
      leaf( name = `ram:CalculationPercent`
            val  = COND #( WHEN ls_charge-percent IS NOT INITIAL THEN decimal( ls_charge-percent ) ) ).
      leaf( name = `ram:BasisAmount`
            val  = COND #( WHEN ls_charge-base_amount IS NOT INITIAL THEN amount( ls_charge-base_amount ) ) ).
      leaf( name = `ram:ActualAmount`
            val  = amount( ls_charge-amount ) ).
      leaf( name = `ram:ReasonCode`
            val  = ls_charge-reason_code ).
      leaf( name = `ram:Reason`
            val  = ls_charge-reason ).
      close( `ram:SpecifiedTradeAllowanceCharge` ).
    ENDLOOP.
    open( `ram:SpecifiedTradeSettlementLineMonetarySummation` ).
    leaf( name = `ram:LineTotalAmount`
          val  = amount( line-net_amount ) ).
    close( `ram:SpecifiedTradeSettlementLineMonetarySummation` ).
    IF line-object_id-id IS NOT INITIAL.
      open( `ram:AdditionalReferencedDocument` ).
      leaf( name = `ram:IssuerAssignedID`
            val  = line-object_id-id ).
      leaf( name = `ram:TypeCode`
            val  = `130` ).
      leaf( name = `ram:ReferenceTypeCode`
            val  = line-object_id-scheme ).
      close( `ram:AdditionalReferencedDocument` ).
    ENDIF.
    IF line-accounting_ref IS NOT INITIAL.
      open( `ram:ReceivableSpecifiedTradeAccountingAccount` ).
      leaf( name = `ram:ID`
            val  = line-accounting_ref ).
      close( `ram:ReceivableSpecifiedTradeAccountingAccount` ).
    ENDIF.
    close( `ram:SpecifiedLineTradeSettlement` ).

    close( `ram:IncludedSupplyChainTradeLineItem` ).

  ENDMETHOD.

  METHOD agreement.

    open( `ram:ApplicableHeaderTradeAgreement` ).
    leaf( name = `ram:BuyerReference`
          val  = invoice-buyer_reference ).
    party( name  = `ram:SellerTradeParty`
           party = invoice-seller ).
    party( name  = `ram:BuyerTradeParty`
           party = invoice-buyer ).
    IF invoice-tax_representative IS NOT INITIAL.
      party( name  = `ram:SellerTaxRepresentativeTradeParty`
             party = invoice-tax_representative ).
    ENDIF.
    reference( name = `ram:SellerOrderReferencedDocument`
               id   = invoice-sales_order_ref ).
    reference( name = `ram:BuyerOrderReferencedDocument`
               id   = invoice-order_ref ).
    reference( name = `ram:ContractReferencedDocument`
               id   = invoice-contract_ref ).
    LOOP AT invoice-t_attachment INTO DATA(ls_attachment).
      open( `ram:AdditionalReferencedDocument` ).
      leaf( name = `ram:IssuerAssignedID`
            val  = ls_attachment-id ).
      leaf( name = `ram:URIID`
            val  = ls_attachment-uri ).
      leaf( name = `ram:TypeCode`
            val  = `916` ).
      leaf( name = `ram:Name`
            val  = ls_attachment-description ).
      IF ls_attachment-content IS NOT INITIAL.
        leaf( name       = `ram:AttachmentBinaryObject`
              val        = zabaputil_cl_util_einv_context=>conv_encode_x_base64( ls_attachment-content )
              attributes = attribute( name = `mimeCode`
                                      val  = ls_attachment-mime_code )
                        && attribute( name = `filename`
                                      val  = ls_attachment-filename ) ).
      ENDIF.
      close( `ram:AdditionalReferencedDocument` ).
    ENDLOOP.
    IF invoice-tender_ref IS NOT INITIAL.
      open( `ram:AdditionalReferencedDocument` ).
      leaf( name = `ram:IssuerAssignedID`
            val  = invoice-tender_ref ).
      leaf( name = `ram:TypeCode`
            val  = `50` ).
      close( `ram:AdditionalReferencedDocument` ).
    ENDIF.
    IF invoice-object_id-id IS NOT INITIAL.
      open( `ram:AdditionalReferencedDocument` ).
      leaf( name = `ram:IssuerAssignedID`
            val  = invoice-object_id-id ).
      leaf( name = `ram:TypeCode`
            val  = `130` ).
      leaf( name = `ram:ReferenceTypeCode`
            val  = invoice-object_id-scheme ).
      close( `ram:AdditionalReferencedDocument` ).
    ENDIF.
    IF invoice-project_ref IS NOT INITIAL.
      open( `ram:SpecifiedProcuringProject` ).
      leaf( name = `ram:ID`
            val  = invoice-project_ref ).
      leaf( name = `ram:Name`
            val  = `Project reference` ).
      close( `ram:SpecifiedProcuringProject` ).
    ENDIF.
    close( `ram:ApplicableHeaderTradeAgreement` ).

  ENDMETHOD.

  METHOD delivery.

    open( `ram:ApplicableHeaderTradeDelivery` ).
    IF    invoice-delivery-party_name     IS NOT INITIAL
       OR invoice-delivery-location_id-id IS NOT INITIAL
       OR invoice-delivery-address        IS NOT INITIAL.
      open( `ram:ShipToTradeParty` ).
      identifiers( VALUE #( ( invoice-delivery-location_id ) ) ).
      leaf( name = `ram:Name`
            val  = invoice-delivery-party_name ).
      address( invoice-delivery-address ).
      close( `ram:ShipToTradeParty` ).
    ENDIF.
    IF invoice-delivery-date IS NOT INITIAL.
      open( `ram:ActualDeliverySupplyChainEvent` ).
      date_time( name = `ram:OccurrenceDateTime`
                 val  = invoice-delivery-date ).
      close( `ram:ActualDeliverySupplyChainEvent` ).
    ENDIF.
    reference( name = `ram:DespatchAdviceReferencedDocument`
               id   = invoice-despatch_advice_ref ).
    reference( name = `ram:ReceivingAdviceReferencedDocument`
               id   = invoice-receiving_advice_ref ).
    close( `ram:ApplicableHeaderTradeDelivery` ).

  ENDMETHOD.

  METHOD settlement.

    open( `ram:ApplicableHeaderTradeSettlement` ).
    leaf( name = `ram:CreditorReferenceID`
          val  = invoice-payment-mandate-creditor_id ).
    leaf( name = `ram:PaymentReference`
          val  = invoice-payment-remittance ).
    leaf( name = `ram:TaxCurrencyCode`
          val  = invoice-tax_currency ).
    leaf( name = `ram:InvoiceCurrencyCode`
          val  = invoice-currency ).
    IF invoice-payee IS NOT INITIAL.
      party( name  = `ram:PayeeTradeParty`
             party = invoice-payee ).
    ENDIF.

    " one payment means per credit transfer account, the first one carries the
    " card and the debited account
    DATA(lt_account) = invoice-payment-t_account.
    IF lt_account IS INITIAL.
      INSERT INITIAL LINE INTO TABLE lt_account.
    ENDIF.
    IF invoice-payment-means_code IS NOT INITIAL.
      DATA(lv_first) = abap_true.
      LOOP AT lt_account INTO DATA(ls_account).
        open( `ram:SpecifiedTradeSettlementPaymentMeans` ).
        leaf( name = `ram:TypeCode`
              val  = invoice-payment-means_code ).
        leaf( name = `ram:Information`
              val  = invoice-payment-means_text ).
        IF lv_first = abap_true AND invoice-payment-card IS NOT INITIAL.
          open( `ram:ApplicableTradeSettlementFinancialCard` ).
          leaf( name = `ram:ID`
                val  = invoice-payment-card-number ).
          leaf( name = `ram:CardholderName`
                val  = invoice-payment-card-holder ).
          close( `ram:ApplicableTradeSettlementFinancialCard` ).
        ENDIF.
        IF lv_first = abap_true AND invoice-payment-mandate-debited_account IS NOT INITIAL.
          open( `ram:PayerPartyDebtorFinancialAccount` ).
          leaf( name = `ram:IBANID`
                val  = invoice-payment-mandate-debited_account ).
          close( `ram:PayerPartyDebtorFinancialAccount` ).
        ENDIF.
        IF ls_account-id IS NOT INITIAL OR ls_account-name IS NOT INITIAL.
          open( `ram:PayeePartyCreditorFinancialAccount` ).
          leaf( name = `ram:IBANID`
                val  = ls_account-id ).
          leaf( name = `ram:AccountName`
                val  = ls_account-name ).
          close( `ram:PayeePartyCreditorFinancialAccount` ).
        ENDIF.
        IF ls_account-provider_id IS NOT INITIAL.
          open( `ram:PayeeSpecifiedCreditorFinancialInstitution` ).
          leaf( name = `ram:BICID`
                val  = ls_account-provider_id ).
          close( `ram:PayeeSpecifiedCreditorFinancialInstitution` ).
        ENDIF.
        close( `ram:SpecifiedTradeSettlementPaymentMeans` ).
        lv_first = abap_false.
      ENDLOOP.
    ENDIF.

    LOOP AT invoice-t_vat INTO DATA(ls_vat).
      open( `ram:ApplicableTradeTax` ).
      leaf( name = `ram:CalculatedAmount`
            val  = amount( ls_vat-tax_amount ) ).
      leaf( name = `ram:TypeCode`
            val  = `VAT` ).
      leaf( name = `ram:ExemptionReason`
            val  = ls_vat-exemption_reason ).
      leaf( name = `ram:BasisAmount`
            val  = amount( ls_vat-taxable_amount ) ).
      leaf( name = `ram:CategoryCode`
            val  = ls_vat-category ).
      leaf( name = `ram:ExemptionReasonCode`
            val  = ls_vat-exemption_code ).
      IF invoice-tax_point_date IS NOT INITIAL.
        open( `ram:TaxPointDate` ).
        leaf( name       = `udt:DateString`
              val        = |{ invoice-tax_point_date }|
              attributes = ` format="102"` ).
        close( `ram:TaxPointDate` ).
      ENDIF.
      leaf( name = `ram:DueDateTypeCode`
            val  = invoice-tax_point_code ).
      IF ls_vat-category <> `O`.
        leaf( name = `ram:RateApplicablePercent`
              val  = decimal( ls_vat-rate ) ).
      ENDIF.
      close( `ram:ApplicableTradeTax` ).
    ENDLOOP.

    IF invoice-period_start IS NOT INITIAL OR invoice-period_end IS NOT INITIAL.
      open( `ram:BillingSpecifiedPeriod` ).
      date_time( name = `ram:StartDateTime`
                 val  = invoice-period_start ).
      date_time( name = `ram:EndDateTime`
                 val  = invoice-period_end ).
      close( `ram:BillingSpecifiedPeriod` ).
    ENDIF.

    LOOP AT invoice-t_allowance_charge INTO DATA(ls_charge).
      open( `ram:SpecifiedTradeAllowanceCharge` ).
      open( `ram:ChargeIndicator` ).
      leaf( name = `udt:Indicator`
            val  = COND #( WHEN ls_charge-charge = abap_true THEN `true` ELSE `false` ) ).
      close( `ram:ChargeIndicator` ).
      leaf( name = `ram:CalculationPercent`
            val  = COND #( WHEN ls_charge-percent IS NOT INITIAL THEN decimal( ls_charge-percent ) ) ).
      leaf( name = `ram:BasisAmount`
            val  = COND #( WHEN ls_charge-base_amount IS NOT INITIAL THEN amount( ls_charge-base_amount ) ) ).
      leaf( name = `ram:ActualAmount`
            val  = amount( ls_charge-amount ) ).
      leaf( name = `ram:ReasonCode`
            val  = ls_charge-reason_code ).
      leaf( name = `ram:Reason`
            val  = ls_charge-reason ).
      category_tax( name     = `ram:CategoryTradeTax`
                    category = ls_charge-vat_category
                    rate     = ls_charge-vat_rate ).
      close( `ram:SpecifiedTradeAllowanceCharge` ).
    ENDLOOP.

    IF    invoice-payment-terms      IS NOT INITIAL
       OR invoice-due_date           IS NOT INITIAL
       OR invoice-payment-mandate-id IS NOT INITIAL.
      open( `ram:SpecifiedTradePaymentTerms` ).
      leaf( name = `ram:Description`
            val  = invoice-payment-terms ).
      date_time( name = `ram:DueDateDateTime`
                 val  = invoice-due_date ).
      leaf( name = `ram:DirectDebitMandateID`
            val  = invoice-payment-mandate-id ).
      close( `ram:SpecifiedTradePaymentTerms` ).
    ENDIF.

    DATA(ls_totals) = invoice-totals.
    open( `ram:SpecifiedTradeSettlementHeaderMonetarySummation` ).
    leaf( name = `ram:LineTotalAmount`
          val  = amount( ls_totals-line_total ) ).
    IF ls_totals-charge_total IS NOT INITIAL
       OR line_exists( invoice-t_allowance_charge[ charge = abap_true ] ).
      leaf( name = `ram:ChargeTotalAmount`
            val  = amount( ls_totals-charge_total ) ).
    ENDIF.
    IF ls_totals-allowance_total IS NOT INITIAL
       OR line_exists( invoice-t_allowance_charge[ charge = abap_false ] ).
      leaf( name = `ram:AllowanceTotalAmount`
            val  = amount( ls_totals-allowance_total ) ).
    ENDIF.
    leaf( name = `ram:TaxBasisTotalAmount`
          val  = amount( ls_totals-net_total ) ).
    leaf( name       = `ram:TaxTotalAmount`
          val        = amount( ls_totals-vat_total )
          attributes = attribute( name = `currencyID`
                                  val  = invoice-currency ) ).
    IF invoice-tax_currency IS NOT INITIAL AND invoice-tax_currency <> invoice-currency.
      leaf( name       = `ram:TaxTotalAmount`
            val        = amount( ls_totals-vat_total_tax_currency )
            attributes = attribute( name = `currencyID`
                                    val  = invoice-tax_currency ) ).
    ENDIF.
    IF ls_totals-rounding IS NOT INITIAL.
      leaf( name = `ram:RoundingAmount`
            val  = amount( ls_totals-rounding ) ).
    ENDIF.
    leaf( name = `ram:GrandTotalAmount`
          val  = amount( ls_totals-gross_total ) ).
    IF ls_totals-paid IS NOT INITIAL.
      leaf( name = `ram:TotalPrepaidAmount`
            val  = amount( ls_totals-paid ) ).
    ENDIF.
    leaf( name = `ram:DuePayableAmount`
          val  = amount( ls_totals-due ) ).
    close( `ram:SpecifiedTradeSettlementHeaderMonetarySummation` ).

    " CII carries one preceding invoice (BG-3): the first one
    IF invoice-t_preceding IS NOT INITIAL.
      DATA(ls_preceding) = invoice-t_preceding[ 1 ].
      open( `ram:InvoiceReferencedDocument` ).
      leaf( name = `ram:IssuerAssignedID`
            val  = ls_preceding-number ).
      IF ls_preceding-issue_date IS NOT INITIAL.
        open( `ram:FormattedIssueDateTime` ).
        leaf( name       = `qdt:DateTimeString`
              val        = |{ ls_preceding-issue_date }|
              attributes = ` format="102"` ).
        close( `ram:FormattedIssueDateTime` ).
      ENDIF.
      close( `ram:InvoiceReferencedDocument` ).
    ENDIF.

    IF invoice-accounting_ref IS NOT INITIAL.
      open( `ram:ReceivableSpecifiedTradeAccountingAccount` ).
      leaf( name = `ram:ID`
            val  = invoice-accounting_ref ).
      close( `ram:ReceivableSpecifiedTradeAccountingAccount` ).
    ENDIF.

    close( `ram:ApplicableHeaderTradeSettlement` ).

  ENDMETHOD.

  METHOD party.

    open( name ).
    identifiers( party-t_id ).
    leaf( name = `ram:Name`
          val  = party-name ).
    leaf( name = `ram:Description`
          val  = party-legal_info ).
    IF party-legal_id-id IS NOT INITIAL OR party-trading_name IS NOT INITIAL.
      open( `ram:SpecifiedLegalOrganization` ).
      leaf( name       = `ram:ID`
            val        = party-legal_id-id
            attributes = attribute( name = `schemeID`
                                    val  = party-legal_id-scheme ) ).
      leaf( name = `ram:TradingBusinessName`
            val  = party-trading_name ).
      close( `ram:SpecifiedLegalOrganization` ).
    ENDIF.
    IF party-contact IS NOT INITIAL.
      open( `ram:DefinedTradeContact` ).
      leaf( name = `ram:PersonName`
            val  = party-contact-name ).
      IF party-contact-phone IS NOT INITIAL.
        open( `ram:TelephoneUniversalCommunication` ).
        leaf( name = `ram:CompleteNumber`
              val  = party-contact-phone ).
        close( `ram:TelephoneUniversalCommunication` ).
      ENDIF.
      IF party-contact-email IS NOT INITIAL.
        open( `ram:EmailURIUniversalCommunication` ).
        leaf( name = `ram:URIID`
              val  = party-contact-email ).
        close( `ram:EmailURIUniversalCommunication` ).
      ENDIF.
      close( `ram:DefinedTradeContact` ).
    ENDIF.
    address( party-address ).
    IF party-electronic_address-id IS NOT INITIAL.
      open( `ram:URIUniversalCommunication` ).
      leaf( name       = `ram:URIID`
            val        = party-electronic_address-id
            attributes = attribute( name = `schemeID`
                                    val  = party-electronic_address-scheme ) ).
      close( `ram:URIUniversalCommunication` ).
    ENDIF.
    IF party-vat_id IS NOT INITIAL.
      open( `ram:SpecifiedTaxRegistration` ).
      leaf( name       = `ram:ID`
            val        = party-vat_id
            attributes = ` schemeID="VA"` ).
      close( `ram:SpecifiedTaxRegistration` ).
    ENDIF.
    IF party-tax_id IS NOT INITIAL.
      open( `ram:SpecifiedTaxRegistration` ).
      leaf( name       = `ram:ID`
            val        = party-tax_id
            attributes = ` schemeID="FC"` ).
      close( `ram:SpecifiedTaxRegistration` ).
    ENDIF.
    close( name ).

  ENDMETHOD.

  METHOD identifiers.

    " the schema wants every ram:ID before the first ram:GlobalID
    LOOP AT t_id INTO DATA(ls_id) WHERE scheme IS INITIAL.
      leaf( name = `ram:ID`
            val  = ls_id-id ).
    ENDLOOP.
    LOOP AT t_id INTO ls_id WHERE scheme IS NOT INITIAL.
      leaf( name       = `ram:GlobalID`
            val        = ls_id-id
            attributes = attribute( name = `schemeID`
                                    val  = ls_id-scheme ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD address.

    IF address IS INITIAL.
      RETURN.
    ENDIF.
    open( `ram:PostalTradeAddress` ).
    leaf( name = `ram:PostcodeCode`
          val  = address-post_code ).
    leaf( name = `ram:LineOne`
          val  = address-line1 ).
    leaf( name = `ram:LineTwo`
          val  = address-line2 ).
    leaf( name = `ram:LineThree`
          val  = address-line3 ).
    leaf( name = `ram:CityName`
          val  = address-city ).
    leaf( name = `ram:CountryID`
          val  = address-country ).
    leaf( name = `ram:CountrySubDivisionName`
          val  = address-subdivision ).
    close( `ram:PostalTradeAddress` ).

  ENDMETHOD.

  METHOD reference.

    IF id IS INITIAL.
      RETURN.
    ENDIF.
    open( name ).
    leaf( name = `ram:IssuerAssignedID`
          val  = id ).
    close( name ).

  ENDMETHOD.

  METHOD category_tax.

    IF category IS INITIAL.
      RETURN.
    ENDIF.
    open( name ).
    leaf( name = `ram:TypeCode`
          val  = `VAT` ).
    leaf( name = `ram:CategoryCode`
          val  = category ).
    " not subject to VAT: no rate
    IF category <> `O`.
      leaf( name = `ram:RateApplicablePercent`
            val  = decimal( rate ) ).
    ENDIF.
    close( name ).

  ENDMETHOD.

ENDCLASS.
