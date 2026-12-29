"! <p class="shorttext synchronized">einvoice - UN/CEFACT CII</p>
"! The invoice of zabapdoc_cl_adoc_einv as UN/CEFACT Cross Industry Invoice (D16B, the
"! syntax EN 16931 binds): write( ) makes the XML of the model, read( ) the model of
"! the XML.
CLASS zabapdoc_cl_adoc_einv_cii DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    CONSTANTS:
      "! The namespaces of a CII document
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

    CONSTANTS:
      "! The specification identifiers (BT-24) of the profiles
      BEGIN OF guideline,
        "! EN 16931
        en16931   TYPE string VALUE `urn:cen.eu:en16931:2017`,
        "! XRechnung 3.0
        xrechnung TYPE string VALUE `urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0`,
        "! ZUGFeRD / Factur-X MINIMUM
        minimum   TYPE string VALUE `urn:factur-x.eu:1p0:minimum`,
        "! ZUGFeRD / Factur-X BASIC WL
        basic_wl  TYPE string VALUE `urn:factur-x.eu:1p0:basicwl`,
        "! ZUGFeRD / Factur-X BASIC
        basic     TYPE string VALUE `urn:cen.eu:en16931:2017#compliant#urn:factur-x.eu:1p0:basic`,
        "! ZUGFeRD / Factur-X EXTENDED
        extended  TYPE string VALUE `urn:cen.eu:en16931:2017#conformant#urn:factur-x.eu:1p0:extended`,
      END OF guideline.

    "! The business process (BT-23) the profile XRECHNUNG writes when the invoice has none
    CONSTANTS business_process_xrechnung TYPE string VALUE `urn:fdc:peppol.eu:2017:poacc:billing:01:1.0`.

    "! The invoice as CII XML. Empty optional fields write no element; amounts are
    "! written with 2 decimals and a dot, quantities, prices and rates without
    "! trailing zeros, dates in the format 102 (YYYYMMDD).
    "! The profile XRECHNUNG writes business_process_xrechnung as BT-23 when the invoice
    "! has no business process: XRechnung asks for one.
    "! The profiles MINIMUM, BASIC WL and BASIC carry a part of the model only: what they
    "! have no place for is left out - left_out( ) lists it. EN 16931 and XRECHNUNG carry one
    "! preceding invoice (BG-3), the first one. EXTENDED writes all the model
    "! holds; the fields EXTENDED adds beyond EN 16931 are not in the model.
    "! @parameter invoice | the invoice; an empty type code is written as 380
    "! @parameter profile | a constant of zabapdoc_cl_adoc_einv=&gt;profiles
    "! @parameter result  | the XML, UTF-8
    "! @raising zabapdoc_cx_adoc_einv_error | the profile or the document type is not supported
    CLASS-METHODS write
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        profile       TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    "! What write( ) leaves out of the invoice for the profile: the path of every element
    "! the profile has no place for (local names from below the root, separated by /),
    "! each once, in the order of the document. For EN 16931 and XRECHNUNG only the second and
    "! every further preceding invoice (BG-3), as InvoiceReferencedDocument[2]: their CII holds
    "! one, UBL holds all of them. Empty for EXTENDED.
    "! @parameter invoice | the invoice
    "! @parameter profile | a constant of zabapdoc_cl_adoc_einv=&gt;profiles
    "! @parameter result  | the paths
    "! @raising zabapdoc_cx_adoc_einv_error | the profile or the document type is not supported
    CLASS-METHODS left_out
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        profile       TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    "! The specification identifier (BT-24) a profile writes
    "! @parameter profile | a constant of zabapdoc_cl_adoc_einv=&gt;profiles
    "! @parameter result  | the identifier
    "! @raising zabapdoc_cx_adoc_einv_error | the profile is not supported
    CLASS-METHODS guideline_id
      IMPORTING
        profile       TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The invoice of a CII document. The elements are recognized by their local names:
    "! the namespace prefixes may be any. An element the model has no place for is left
    "! out, with everything inside it; skipped( ) lists them.
    "! @parameter xml    | the XML
    "! @parameter result | the invoice
    "! @raising zabapdoc_cx_adoc_einv_error | the XML is not well-formed or its root is not CrossIndustryInvoice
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
    "! number (XML-SCHEMA) or no date (CII-DT-097). The path is that of the
    "! element in the XML
    "! @parameter result | the findings, in the order of the document
    CLASS-METHODS findings
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! The XML written so far
    DATA mv_xml   TYPE string.
    "! The local names of the elements open, from the root
    DATA mt_open  TYPE string_table.
    "! The depth of an element left out, while its content is left out with it; else 0
    DATA mv_skip  TYPE i.
    "! The paths the profile has a place for; empty: every path
    TYPES temp2_8966abaa8c TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
DATA mt_allowed TYPE temp2_8966abaa8c.
    "! The paths left out
    DATA mt_left_out TYPE string_table.
    "! abap_true: the schema of the profile takes one preceding invoice (BG-3) only - the CII
    "! D16B of EN 16931 and XRechnung; that of Factur-X takes any number
    DATA mv_one_preceding TYPE abap_bool.

    "! A writer that has written the invoice in the profile
    CLASS-METHODS writer
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        profile       TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_einv_cii.

    "! The paths of the elements a profile of ZUGFeRD that is a subset has a place for -
    "! generated by .github/scripts/profiles.mjs; empty for any other profile
    CLASS-METHODS allowed_paths
      IMPORTING
        profile       TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

    "! abap_true when the element (a local name) below the open ones is written; notes
    "! what is left out, unless note is abap_false
    METHODS allowed
      IMPORTING
        name          TYPE string
        note          TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE abap_bool.
    "! The depth of the next element
    DATA mv_depth TYPE i.
    "! The length of mv_xml after the last open tag - an element closed right after it is empty
    DATA mv_opened TYPE i.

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
        val           TYPE zabapdoc_cl_adoc_einv=>ty_amount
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

    METHODS line
      IMPORTING
        line TYPE zabapdoc_cl_adoc_einv=>ty_s_line.

    METHODS agreement
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    METHODS delivery
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    METHODS settlement
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! The invoice without the party fields EN 16931 has no business term for: the additional
    "! legal information of the buyer, all but identifiers, name and legal registration of
    "! the payee (BG-10), all but name, VAT identifier and address of the tax representative
    "! (BG-11). EXTENDED has terms of its own for them; the subsets filter by path
    CLASS-METHODS only_role_fields
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! A trade party: the identifiers, name, legal organization, contact, address,
    "! electronic address and tax registrations
    METHODS party
      IMPORTING
        name  TYPE string
        party TYPE zabapdoc_cl_adoc_einv=>ty_s_party.

    METHODS identifiers
      IMPORTING
        t_id TYPE zabapdoc_cl_adoc_einv=>ty_t_id.

    METHODS address
      IMPORTING
        address TYPE zabapdoc_cl_adoc_einv=>ty_s_address.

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
        rate     TYPE zabapdoc_cl_adoc_einv=>ty_percent.

    "! What the last read( ) left out
    CLASS-DATA gt_skipped TYPE string_table.
    "! What the last read( ) found
    CLASS-DATA gt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.

    " ---- reading ----
    "! The invoice read so far
    DATA ms_invoice    TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    "! The text of the element that is open
    DATA mv_text       TYPE string.
    "! The same text with the white space before and behind it
    DATA mv_raw        TYPE string.
    "! The tax scheme of the VAT category just read; empty: it names none
    DATA mv_vat_scheme  TYPE string.
    "! The paths of the numbers read, until the group they are missed in closes
    TYPES temp3_8966abaa8c TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
DATA mt_number     TYPE temp3_8966abaa8c.
    "! The path of that element below the root
    DATA mv_path       TYPE string.
    "! The attributes of the element opened last
    DATA mt_attribute  TYPE zabapdoc_cl_adoc_einv_context=>ty_t_xml_attribute.
    "! The line, the party, the allowance or charge, the VAT row being read
    DATA mr_line       TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_line.
    DATA mr_party      TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_party.
    DATA mr_charge     TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_allowance_charge.
    DATA mr_line_charge TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_line_allowance_charge.
    DATA mr_vat        TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_vat.
    DATA mr_account    TYPE REF TO zabapdoc_cl_adoc_einv=>ty_s_account.
    "! The deliver-to party, read as a party and taken over when it closes
    DATA ms_ship_to    TYPE zabapdoc_cl_adoc_einv=>ty_s_party.
    "! A referenced document, dispatched by its type code when it closes
    DATA ms_document   TYPE zabapdoc_cl_adoc_einv=>ty_s_attachment.
    DATA mv_doc_type   TYPE string.
    DATA mv_doc_scheme TYPE string.

    "! Every node of the document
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

    "! An element of a trade party; ship_to admits only what the delivery has a place for
    METHODS party_element
      IMPORTING
        path          TYPE string
        closing       TYPE abap_bool
        ship_to       TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The value of an attribute of the element opened last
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

    "! Notes a second payment means with another code
    METHODS other_means
      IMPORTING
        code TYPE string.

    "! Notes a VAT category whose tax scheme is not VAT: for the rules it is none
    METHODS need_vat
      IMPORTING
        category TYPE csequence
        rule     TYPE string
        term     TYPE string.

    "! The text as a quantity, a price or a rate; a text that is no number is skipped
    METHODS to_decimal
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_price.

    "! The text as a date of the format 102; anything else is skipped
    METHODS to_date
      RETURNING
        VALUE(result) TYPE d.

    "! True when eight digits, YYYYMMDD, are a day of the calendar
    CLASS-METHODS is_date
      IMPORTING
        digits        TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The text as an indicator: true or 1
    METHODS to_bool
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

    "! The rest of path behind prefix and a slash - empty when path does not start so
    CLASS-METHODS behind
      IMPORTING
        path          TYPE string
        prefix        TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! Two texts, a line feed between them when both are there
    CLASS-METHODS join
      IMPORTING
        first         TYPE string
        second        TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS zabapdoc_cl_adoc_einv_cii IMPLEMENTATION.

  METHOD write.

    result = zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( writer( invoice = invoice
                                                                                profile = profile )->mv_xml ).

  ENDMETHOD.

  METHOD left_out.

    result = writer( invoice = invoice
                     profile = profile )->mt_left_out.

  ENDMETHOD.

  METHOD writer.

    DATA lv_profile TYPE string.
    DATA temp66 TYPE string.
    DATA lv_type_code LIKE temp66.
    DATA ls_invoice LIKE invoice.
    DATA lt_allowed TYPE string_table.
    DATA lv_path LIKE LINE OF lt_allowed.
    lv_profile = guideline_id( profile ).

    IF invoice-type_code IS INITIAL.
      temp66 = zabapdoc_cl_adoc_einv=>type_codes-invoice.
    ELSE.
      temp66 = invoice-type_code.
    ENDIF.
    lv_type_code = temp66.
    IF     lv_type_code <> zabapdoc_cl_adoc_einv=>type_codes-invoice
       AND lv_type_code <> zabapdoc_cl_adoc_einv=>type_codes-credit_note
       AND lv_type_code <> zabapdoc_cl_adoc_einv=>type_codes-corrected
       AND lv_type_code <> zabapdoc_cl_adoc_einv=>type_codes-self_billed.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
        EXPORTING
          val = |Document type { lv_type_code } is not supported|.
    ENDIF.

    CREATE OBJECT result TYPE zabapdoc_cl_adoc_einv_cii.
    ls_invoice = invoice.
    ls_invoice-type_code = lv_type_code.
    IF ls_invoice-business_process IS INITIAL AND lv_profile = guideline-xrechnung.
      ls_invoice-business_process = business_process_xrechnung.
    ENDIF.
    IF lv_profile = guideline-en16931 OR lv_profile = guideline-xrechnung.
      ls_invoice = only_role_fields( ls_invoice ).
      result->mv_one_preceding = abap_true.
    ENDIF.
    lt_allowed = allowed_paths( lv_profile ).
    LOOP AT lt_allowed INTO lv_path.
      INSERT lv_path INTO TABLE result->mt_allowed.
    ENDLOOP.
    result->document( invoice = ls_invoice
                      profile = lv_profile ).

  ENDMETHOD.

  METHOD only_role_fields.

    result = invoice.
    CLEAR result-buyer-legal_info.
    CLEAR result-payee.
    result-payee-t_id = invoice-payee-t_id.
    result-payee-name = invoice-payee-name.
    result-payee-legal_id = invoice-payee-legal_id.
    CLEAR result-tax_representative.
    result-tax_representative-name = invoice-tax_representative-name.
    result-tax_representative-vat_id = invoice-tax_representative-vat_id.
    result-tax_representative-address = invoice-tax_representative-address.

  ENDMETHOD.

  METHOD allowed_paths.

    " BEGIN GENERATED - .github/scripts/profiles.mjs, the schemas of Mustang dfc7d46887b19f1f67af136f91e97e72150c8cf4
    CASE profile.
      WHEN guideline-minimum.
        " MINIMUM: 37 elements
        INSERT `ExchangedDocumentContext` INTO TABLE result.
        INSERT `ExchangedDocumentContext/BusinessProcessSpecifiedDocumentContextParameter` INTO TABLE result.
        INSERT `ExchangedDocumentContext/BusinessProcessSpecifiedDocumentContextParameter/ID` INTO TABLE result.
        INSERT `ExchangedDocumentContext/GuidelineSpecifiedDocumentContextParameter` INTO TABLE result.
        INSERT `ExchangedDocumentContext/GuidelineSpecifiedDocumentContextParameter/ID` INTO TABLE result.
        INSERT `ExchangedDocument` INTO TABLE result.
        INSERT `ExchangedDocument/ID` INTO TABLE result.
        INSERT `ExchangedDocument/TypeCode` INTO TABLE result.
        INSERT `ExchangedDocument/IssueDateTime` INTO TABLE result.
        INSERT `ExchangedDocument/IssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerReference` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument/IssuerAssignedID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceCurrencyCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TaxBasisTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TaxTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/GrandTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/DuePayableAmount` INTO TABLE result.
      WHEN guideline-basic_wl.
        " BASIC WL: 190 elements
        INSERT `ExchangedDocumentContext` INTO TABLE result.
        INSERT `ExchangedDocumentContext/BusinessProcessSpecifiedDocumentContextParameter` INTO TABLE result.
        INSERT `ExchangedDocumentContext/BusinessProcessSpecifiedDocumentContextParameter/ID` INTO TABLE result.
        INSERT `ExchangedDocumentContext/GuidelineSpecifiedDocumentContextParameter` INTO TABLE result.
        INSERT `ExchangedDocumentContext/GuidelineSpecifiedDocumentContextParameter/ID` INTO TABLE result.
        INSERT `ExchangedDocument` INTO TABLE result.
        INSERT `ExchangedDocument/ID` INTO TABLE result.
        INSERT `ExchangedDocument/TypeCode` INTO TABLE result.
        INSERT `ExchangedDocument/IssueDateTime` INTO TABLE result.
        INSERT `ExchangedDocument/IssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `ExchangedDocument/IncludedNote` INTO TABLE result.
        INSERT `ExchangedDocument/IncludedNote/Content` INTO TABLE result.
        INSERT `ExchangedDocument/IncludedNote/SubjectCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerReference` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedLegalOrganization/TradingBusinessName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/PostcodeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/LineOne` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/LineTwo` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/LineThree` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/CityName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/CountrySubDivisionName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/URIUniversalCommunication` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/URIUniversalCommunication/URIID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedLegalOrganization/TradingBusinessName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/PostcodeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/LineOne` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/LineTwo` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/LineThree` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/CityName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/CountrySubDivisionName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/URIUniversalCommunication` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/URIUniversalCommunication/URIID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/SpecifiedLegalOrganization/TradingBusinessName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/PostcodeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/LineOne` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/LineTwo` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/LineThree` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/CityName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/CountrySubDivisionName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/URIUniversalCommunication` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/URIUniversalCommunication/URIID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument/IssuerAssignedID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument/FormattedIssueDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument/FormattedIssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/ContractReferencedDocument` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/ContractReferencedDocument/IssuerAssignedID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/ContractReferencedDocument/FormattedIssueDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/ContractReferencedDocument/FormattedIssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/SpecifiedLegalOrganization/TradingBusinessName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/PostcodeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/LineOne` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/LineTwo` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/LineThree` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/CityName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/CountrySubDivisionName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/URIUniversalCommunication` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/URIUniversalCommunication/URIID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ActualDeliverySupplyChainEvent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ActualDeliverySupplyChainEvent/OccurrenceDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ActualDeliverySupplyChainEvent/OccurrenceDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/DespatchAdviceReferencedDocument` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/DespatchAdviceReferencedDocument/IssuerAssignedID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/DespatchAdviceReferencedDocument/FormattedIssueDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/DespatchAdviceReferencedDocument/FormattedIssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/CreditorReferenceID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PaymentReference` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/TaxCurrencyCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceCurrencyCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/SpecifiedLegalOrganization/TradingBusinessName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/PostcodeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/LineOne` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/LineTwo` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/LineThree` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/CityName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/CountrySubDivisionName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/URIUniversalCommunication` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/URIUniversalCommunication/URIID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/TypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayerPartyDebtorFinancialAccount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayerPartyDebtorFinancialAccount/IBANID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount/IBANID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount/ProprietaryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/CalculatedAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/TypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/ExemptionReason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/CategoryCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/ExemptionReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/DueDateTypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/RateApplicablePercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/StartDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/StartDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/EndDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/EndDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ChargeIndicator` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ChargeIndicator/Indicator` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CalculationPercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ActualAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/Reason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/CalculatedAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/TypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/ExemptionReason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/CategoryCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/ExemptionReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/DueDateTypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/RateApplicablePercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/Description` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/DueDateDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/DueDateDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/DirectDebitMandateID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/LineTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/ChargeTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/AllowanceTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TaxBasisTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TaxTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/GrandTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TotalPrepaidAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/DuePayableAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument/IssuerAssignedID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument/FormattedIssueDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument/FormattedIssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ReceivableSpecifiedTradeAccountingAccount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ReceivableSpecifiedTradeAccountingAccount/ID` INTO TABLE result.
      WHEN guideline-basic.
        " BASIC: 276 elements
        INSERT `ExchangedDocumentContext` INTO TABLE result.
        INSERT `ExchangedDocumentContext/BusinessProcessSpecifiedDocumentContextParameter` INTO TABLE result.
        INSERT `ExchangedDocumentContext/BusinessProcessSpecifiedDocumentContextParameter/ID` INTO TABLE result.
        INSERT `ExchangedDocumentContext/GuidelineSpecifiedDocumentContextParameter` INTO TABLE result.
        INSERT `ExchangedDocumentContext/GuidelineSpecifiedDocumentContextParameter/ID` INTO TABLE result.
        INSERT `ExchangedDocument` INTO TABLE result.
        INSERT `ExchangedDocument/ID` INTO TABLE result.
        INSERT `ExchangedDocument/TypeCode` INTO TABLE result.
        INSERT `ExchangedDocument/IssueDateTime` INTO TABLE result.
        INSERT `ExchangedDocument/IssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `ExchangedDocument/IncludedNote` INTO TABLE result.
        INSERT `ExchangedDocument/IncludedNote/Content` INTO TABLE result.
        INSERT `ExchangedDocument/IncludedNote/SubjectCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/AssociatedDocumentLineDocument` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/AssociatedDocumentLineDocument/LineID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/AssociatedDocumentLineDocument/IncludedNote` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/AssociatedDocumentLineDocument/IncludedNote/Content` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/AssociatedDocumentLineDocument/IncludedNote/SubjectCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedTradeProduct` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedTradeProduct/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedTradeProduct/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/ChargeAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/BasisQuantity` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/ChargeIndicator` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/ChargeIndicator/Indicator` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/CalculationPercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/ActualAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/ReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/Reason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/CalculatedAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/TypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/ExemptionReason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/CategoryCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/ExemptionReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/DueDateTypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/RateApplicablePercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/ChargeAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/BasisQuantity` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/ChargeIndicator` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/ChargeIndicator/Indicator` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/CalculationPercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/ActualAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/ReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/Reason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/CalculatedAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/TypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/ExemptionReason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/CategoryCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/ExemptionReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/DueDateTypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeAgreement/NetPriceProductTradePrice/AppliedTradeAllowanceCharge/CategoryTradeTax/RateApplicablePercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeDelivery` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeDelivery/BilledQuantity` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax/CalculatedAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax/TypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax/ExemptionReason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax/CategoryCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax/ExemptionReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax/DueDateTypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax/RateApplicablePercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/BillingSpecifiedPeriod` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/BillingSpecifiedPeriod/StartDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/BillingSpecifiedPeriod/StartDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/BillingSpecifiedPeriod/EndDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/BillingSpecifiedPeriod/EndDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/ChargeIndicator` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/ChargeIndicator/Indicator` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CalculationPercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/ActualAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/ReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/Reason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/CalculatedAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/TypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/ExemptionReason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/CategoryCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/ExemptionReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/DueDateTypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/RateApplicablePercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeSettlementLineMonetarySummation` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeSettlementLineMonetarySummation/LineTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerReference` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedLegalOrganization/TradingBusinessName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/PostcodeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/LineOne` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/LineTwo` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/LineThree` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/CityName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/PostalTradeAddress/CountrySubDivisionName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/URIUniversalCommunication` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/URIUniversalCommunication/URIID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedLegalOrganization/TradingBusinessName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/PostcodeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/LineOne` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/LineTwo` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/LineThree` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/CityName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress/CountrySubDivisionName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/URIUniversalCommunication` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/URIUniversalCommunication/URIID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/SpecifiedLegalOrganization/TradingBusinessName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/PostcodeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/LineOne` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/LineTwo` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/LineThree` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/CityName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/PostalTradeAddress/CountrySubDivisionName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/URIUniversalCommunication` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/URIUniversalCommunication/URIID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTaxRepresentativeTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument/IssuerAssignedID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument/FormattedIssueDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument/FormattedIssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/ContractReferencedDocument` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/ContractReferencedDocument/IssuerAssignedID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/ContractReferencedDocument/FormattedIssueDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/ContractReferencedDocument/FormattedIssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/SpecifiedLegalOrganization/TradingBusinessName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/PostcodeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/LineOne` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/LineTwo` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/LineThree` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/CityName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/PostalTradeAddress/CountrySubDivisionName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/URIUniversalCommunication` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/URIUniversalCommunication/URIID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ShipToTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ActualDeliverySupplyChainEvent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ActualDeliverySupplyChainEvent/OccurrenceDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ActualDeliverySupplyChainEvent/OccurrenceDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/DespatchAdviceReferencedDocument` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/DespatchAdviceReferencedDocument/IssuerAssignedID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/DespatchAdviceReferencedDocument/FormattedIssueDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/DespatchAdviceReferencedDocument/FormattedIssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/CreditorReferenceID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PaymentReference` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/TaxCurrencyCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceCurrencyCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/GlobalID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/Name` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/SpecifiedLegalOrganization` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/SpecifiedLegalOrganization/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/SpecifiedLegalOrganization/TradingBusinessName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/PostcodeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/LineOne` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/LineTwo` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/LineThree` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/CityName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/CountryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/PostalTradeAddress/CountrySubDivisionName` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/URIUniversalCommunication` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/URIUniversalCommunication/URIID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/SpecifiedTaxRegistration` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PayeeTradeParty/SpecifiedTaxRegistration/ID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/TypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayerPartyDebtorFinancialAccount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayerPartyDebtorFinancialAccount/IBANID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount/IBANID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount/ProprietaryID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/CalculatedAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/TypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/ExemptionReason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/CategoryCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/ExemptionReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/DueDateTypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/RateApplicablePercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/StartDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/StartDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/EndDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/EndDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ChargeIndicator` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ChargeIndicator/Indicator` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CalculationPercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ActualAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/Reason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/CalculatedAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/TypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/ExemptionReason` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/BasisAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/CategoryCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/ExemptionReasonCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/DueDateTypeCode` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/RateApplicablePercent` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/Description` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/DueDateDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/DueDateDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/DirectDebitMandateID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/LineTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/ChargeTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/AllowanceTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TaxBasisTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TaxTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/GrandTotalAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TotalPrepaidAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/DuePayableAmount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument/IssuerAssignedID` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument/FormattedIssueDateTime` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument/FormattedIssueDateTime/DateTimeString` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ReceivableSpecifiedTradeAccountingAccount` INTO TABLE result.
        INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ReceivableSpecifiedTradeAccountingAccount/ID` INTO TABLE result.
    ENDCASE.
    " END GENERATED

  ENDMETHOD.

  METHOD allowed.

    DATA lv_path TYPE string.
    DATA lv_open LIKE LINE OF mt_open.
    DATA temp67 LIKE sy-subrc.
      DATA temp68 LIKE sy-subrc.

    result = abap_true.
    " the root, and what the profile carries as a whole
    IF mt_open IS INITIAL OR mt_allowed IS INITIAL.
      RETURN.
    ENDIF.
    " the path below the root
    LOOP AT mt_open INTO lv_open FROM 2.
      lv_path = |{ lv_path }{ lv_open }/|.
    ENDLOOP.
    lv_path = lv_path && name.
    READ TABLE mt_allowed WITH KEY table_line = lv_path TRANSPORTING NO FIELDS.
    temp67 = sy-subrc.
    IF NOT temp67 = 0.
      result = abap_false.
      IF note = abap_true.
        READ TABLE mt_left_out WITH KEY table_line = lv_path TRANSPORTING NO FIELDS.
        temp68 = sy-subrc.
      ENDIF.
      IF note = abap_true AND NOT temp68 = 0.
        INSERT lv_path INTO TABLE mt_left_out.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD guideline_id.

    DATA temp1 TYPE string.
    temp1 = to_upper( profile ).
    CASE temp1.
      WHEN zabapdoc_cl_adoc_einv=>profiles-en16931.
        result = guideline-en16931.
      WHEN zabapdoc_cl_adoc_einv=>profiles-xrechnung.
        result = guideline-xrechnung.
      WHEN zabapdoc_cl_adoc_einv=>profiles-minimum.
        result = guideline-minimum.
      WHEN zabapdoc_cl_adoc_einv=>profiles-basic_wl.
        result = guideline-basic_wl.
      WHEN zabapdoc_cl_adoc_einv=>profiles-basic.
        result = guideline-basic.
      WHEN zabapdoc_cl_adoc_einv=>profiles-extended.
        result = guideline-extended.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
          EXPORTING
            val = |Profile { profile } is not supported in CII|.
    ENDCASE.

  ENDMETHOD.

  METHOD open.

    DATA lv_name TYPE string.
    DATA lv_piece TYPE string.
    lv_name = substring_after( val = name sub = `:` ).
    IF mv_skip = 0 AND allowed( lv_name ) = abap_false.
      mv_skip = lines( mt_open ) + 1.
    ENDIF.
    INSERT lv_name INTO TABLE mt_open.
    IF mv_skip > 0.
      RETURN.
    ENDIF.
    " the piece first: only `text = text && piece` is appended in place, a call in the
    " expression makes the kernel copy the whole XML for each element
    lv_piece = |{ repeat( val = `  `
                                occ = mv_depth ) }<{ name }{ attributes }>\n|.
    mv_xml = mv_xml && lv_piece.
    mv_depth = mv_depth + 1.
    mv_opened = strlen( mv_xml ).

  ENDMETHOD.

  METHOD close.

    DATA lv_depth TYPE i.
    DATA lv_piece TYPE string.
    lv_depth = lines( mt_open ).
    DELETE mt_open INDEX lv_depth.
    IF mv_skip > 0.
      IF mv_skip = lv_depth.
        mv_skip = 0.
      ENDIF.
      RETURN.
    ENDIF.
    mv_depth = mv_depth - 1.
    " an element without content as <name/>: a schema that wants it empty allows no blank either
    IF strlen( mv_xml ) = mv_opened.
      mv_xml = |{ substring( val = mv_xml len = mv_opened - 2 ) }/>\n|.
      RETURN.
    ENDIF.
    lv_piece = |{ repeat( val = `  `
                                occ = mv_depth ) }</{ name }>\n|.
    mv_xml = mv_xml && lv_piece.

  ENDMETHOD.

  METHOD leaf.
    DATA lv_note LIKE abap_true.
    DATA lv_piece TYPE string.

    IF val IS INITIAL OR mv_skip > 0.
      RETURN.
    ENDIF.
    " a zero amount is written where EN 16931 asks for one - left out, it is no field filled
    lv_note = abap_true.
    IF matches( val = val regex = `-?0+(\.0+)?` ).
      lv_note = abap_false.
    ENDIF.
    IF allowed( name = substring_after( val = name sub = `:` ) note = lv_note ) = abap_false.
      RETURN.
    ENDIF.
    lv_piece = |{ repeat( val = `  `
                                occ = mv_depth ) }<{ name }{ attributes }>|
                  && |{ zabapdoc_cl_adoc_einv_context=>c_escape_xml( val ) }</{ name }>\n|.
    mv_xml = mv_xml && lv_piece.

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
    result = | { name }="{ zabapdoc_cl_adoc_einv_context=>c_escape_xml( val ) }"|.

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
    DATA ls_note LIKE LINE OF invoice-t_note.
    DATA ls_line LIKE LINE OF invoice-t_line.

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
    LOOP AT invoice-t_note INTO ls_note.
      open( `ram:IncludedNote` ).
      leaf( name = `ram:Content`
            val  = ls_note-text ).
      leaf( name = `ram:SubjectCode`
            val  = ls_note-subject_code ).
      close( `ram:IncludedNote` ).
    ENDLOOP.
    close( `rsm:ExchangedDocument` ).

    open( `rsm:SupplyChainTradeTransaction` ).
    LOOP AT invoice-t_line INTO ls_line.
      line( ls_line ).
    ENDLOOP.
    agreement( invoice ).
    delivery( invoice ).
    settlement( invoice ).
    close( `rsm:SupplyChainTradeTransaction` ).

    close( `rsm:CrossIndustryInvoice` ).

  ENDMETHOD.

  METHOD line.
    DATA ls_attribute LIKE LINE OF line-t_attribute.
    DATA ls_class LIKE LINE OF line-t_classification.
    DATA temp69 TYPE string.
    DATA lv_base_quantity LIKE temp69.
    DATA lv_base_unit TYPE string.
    DATA ls_charge LIKE LINE OF line-t_allowance_charge.
      DATA temp70 TYPE string.
      DATA temp71 TYPE string.
      DATA temp72 TYPE string.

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
    LOOP AT line-t_attribute INTO ls_attribute.
      open( `ram:ApplicableProductCharacteristic` ).
      leaf( name = `ram:Description`
            val  = ls_attribute-name ).
      leaf( name = `ram:Value`
            val  = ls_attribute-value ).
      close( `ram:ApplicableProductCharacteristic` ).
    ENDLOOP.
    LOOP AT line-t_classification INTO ls_class.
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

    IF line-price_base_quantity IS NOT INITIAL.
      temp69 = decimal( line-price_base_quantity ).
    ELSE.
      CLEAR temp69.
    ENDIF.
    lv_base_quantity = temp69.
    lv_base_unit = attribute( name = `unitCode`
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
    LOOP AT line-t_allowance_charge INTO ls_charge.
      open( `ram:SpecifiedTradeAllowanceCharge` ).
      open( `ram:ChargeIndicator` ).
      IF ls_charge-charge = abap_true.
        temp70 = `true`.
      ELSE.
        temp70 = `false`.
      ENDIF.
      leaf( name = `udt:Indicator`
            val  = temp70 ).
      close( `ram:ChargeIndicator` ).
      IF ls_charge-percent IS NOT INITIAL.
        temp71 = decimal( ls_charge-percent ).
      ELSE.
        CLEAR temp71.
      ENDIF.
      leaf( name = `ram:CalculationPercent`
            val  = temp71 ).
      IF ls_charge-base_amount IS NOT INITIAL.
        temp72 = amount( ls_charge-base_amount ).
      ELSE.
        CLEAR temp72.
      ENDIF.
      leaf( name = `ram:BasisAmount`
            val  = temp72 ).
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
    DATA ls_attachment LIKE LINE OF invoice-t_attachment.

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
    LOOP AT invoice-t_attachment INTO ls_attachment.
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
              val        = zabapdoc_cl_adoc_einv_context=>conv_encode_x_base64( ls_attachment-content )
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
      DATA temp73 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.

    open( `ram:ApplicableHeaderTradeDelivery` ).
    IF    invoice-delivery-party_name     IS NOT INITIAL
       OR invoice-delivery-location_id-id IS NOT INITIAL
       OR invoice-delivery-address        IS NOT INITIAL.
      open( `ram:ShipToTradeParty` ).
      CLEAR temp73.
      INSERT invoice-delivery-location_id INTO TABLE temp73.
      identifiers( temp73 ).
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
    DATA lt_account LIKE invoice-payment-t_account.
      DATA lv_first LIKE abap_true.
      DATA ls_account LIKE LINE OF lt_account.
    DATA lv_tax_point_date LIKE invoice-tax_point_date.
    DATA ls_vat LIKE LINE OF invoice-t_vat.
    DATA ls_charge LIKE LINE OF invoice-t_allowance_charge.
      DATA temp75 TYPE string.
      DATA temp76 TYPE string.
      DATA temp77 TYPE string.
    DATA ls_totals LIKE invoice-totals.
    DATA temp78 LIKE sy-subrc.
    DATA temp79 LIKE sy-tabix.
    DATA temp80 LIKE sy-subrc.
    DATA temp81 LIKE sy-tabix.
    DATA ls_preceding LIKE LINE OF invoice-t_preceding.
        DATA temp82 LIKE LINE OF mt_left_out.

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
    lt_account = invoice-payment-t_account.
    IF lt_account IS INITIAL.
      INSERT INITIAL LINE INTO TABLE lt_account.
    ENDIF.
    IF invoice-payment-means_code IS NOT INITIAL.
      lv_first = abap_true.
      LOOP AT lt_account INTO ls_account.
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

    " the tax point date (BT-7) is one of the invoice: in the first breakdown only - CII-SR-461
    lv_tax_point_date = invoice-tax_point_date.
    LOOP AT invoice-t_vat INTO ls_vat.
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
      IF lv_tax_point_date IS NOT INITIAL.
        open( `ram:TaxPointDate` ).
        leaf( name       = `udt:DateString`
              val        = |{ lv_tax_point_date }|
              attributes = ` format="102"` ).
        close( `ram:TaxPointDate` ).
        CLEAR lv_tax_point_date.
      ENDIF.
      leaf( name = `ram:DueDateTypeCode`
            val  = invoice-tax_point_code ).
      " the rate of the breakdown (BT-119) is always there, 0 for not subject to VAT - BR-DE-14
      leaf( name = `ram:RateApplicablePercent`
            val  = decimal( ls_vat-rate ) ).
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

    LOOP AT invoice-t_allowance_charge INTO ls_charge.
      open( `ram:SpecifiedTradeAllowanceCharge` ).
      open( `ram:ChargeIndicator` ).
      IF ls_charge-charge = abap_true.
        temp75 = `true`.
      ELSE.
        temp75 = `false`.
      ENDIF.
      leaf( name = `udt:Indicator`
            val  = temp75 ).
      close( `ram:ChargeIndicator` ).
      IF ls_charge-percent IS NOT INITIAL.
        temp76 = decimal( ls_charge-percent ).
      ELSE.
        CLEAR temp76.
      ENDIF.
      leaf( name = `ram:CalculationPercent`
            val  = temp76 ).
      IF ls_charge-base_amount IS NOT INITIAL.
        temp77 = amount( ls_charge-base_amount ).
      ELSE.
        CLEAR temp77.
      ENDIF.
      leaf( name = `ram:BasisAmount`
            val  = temp77 ).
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

    ls_totals = invoice-totals.
    open( `ram:SpecifiedTradeSettlementHeaderMonetarySummation` ).
    leaf( name = `ram:LineTotalAmount`
          val  = amount( ls_totals-line_total ) ).
    IF NOT ( ls_totals-charge_total IS NOT INITIAL ).
      temp79 = sy-tabix.
      READ TABLE invoice-t_allowance_charge WITH KEY charge = abap_true TRANSPORTING NO FIELDS.
      temp78 = sy-subrc.
      sy-tabix = temp79.
    ENDIF.
    IF ls_totals-charge_total IS NOT INITIAL
       OR temp78 = 0.
      leaf( name = `ram:ChargeTotalAmount`
            val  = amount( ls_totals-charge_total ) ).
    ENDIF.
    IF NOT ( ls_totals-allowance_total IS NOT INITIAL ).
      temp81 = sy-tabix.
      READ TABLE invoice-t_allowance_charge WITH KEY charge = abap_false TRANSPORTING NO FIELDS.
      temp80 = sy-subrc.
      sy-tabix = temp81.
    ENDIF.
    IF ls_totals-allowance_total IS NOT INITIAL
       OR temp80 = 0.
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

    LOOP AT invoice-t_preceding INTO ls_preceding.
      IF sy-tabix > 1 AND mv_one_preceding = abap_true.
        temp82 = |SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument[{ sy-tabix }]|.
        INSERT temp82
               INTO TABLE mt_left_out.
        CONTINUE.
      ENDIF.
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
    ENDLOOP.

    IF invoice-accounting_ref IS NOT INITIAL.
      open( `ram:ReceivableSpecifiedTradeAccountingAccount` ).
      leaf( name = `ram:ID`
            val  = invoice-accounting_ref ).
      close( `ram:ReceivableSpecifiedTradeAccountingAccount` ).
    ENDIF.

    close( `ram:ApplicableHeaderTradeSettlement` ).

  ENDMETHOD.

  METHOD party.
    DATA lv_trading_name LIKE party-trading_name.

    open( name ).
    identifiers( party-t_id ).
    leaf( name = `ram:Name`
          val  = party-name ).
    leaf( name = `ram:Description`
          val  = party-legal_info ).
    " a trading name alone: no empty element where the profile has no place for it
    lv_trading_name = party-trading_name.
    IF     lv_trading_name IS NOT INITIAL AND mv_skip = 0
       AND allowed( `SpecifiedLegalOrganization/TradingBusinessName` ) = abap_false.
      CLEAR lv_trading_name.
    ENDIF.
    IF party-legal_id-id IS NOT INITIAL OR lv_trading_name IS NOT INITIAL.
      open( `ram:SpecifiedLegalOrganization` ).
      leaf( name       = `ram:ID`
            val        = party-legal_id-id
            attributes = attribute( name = `schemeID`
                                    val  = party-legal_id-scheme ) ).
      leaf( name = `ram:TradingBusinessName`
            val  = lv_trading_name ).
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
    DATA ls_id LIKE LINE OF t_id.
    LOOP AT t_id INTO ls_id WHERE scheme IS INITIAL.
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
    " not subject to VAT: no rate at a line, an allowance or a charge - BR-O-05, -06, -07
    IF category <> `O`.
      leaf( name = `ram:RateApplicablePercent`
            val  = decimal( rate ) ).
    ENDIF.
    close( name ).

  ENDMETHOD.

  METHOD read.

    DATA lo_reader TYPE REF TO zabapdoc_cl_adoc_einv_cii.
    CREATE OBJECT lo_reader TYPE zabapdoc_cl_adoc_einv_cii.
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

    DATA lv_kind  TYPE string.
    DATA lv_name  TYPE string.
    DATA lv_value TYPE string.
    DATA lt_attribute TYPE zabapdoc_cl_adoc_einv_context=>ty_t_xml_attribute.
    DATA lt_path  TYPE string_table.
    " the depth up to which a left out element reaches; 0: nothing left out
    DATA lv_skip  TYPE i.

    DATA lo_xml TYPE REF TO object.
          DATA lv_path TYPE string.
            DATA temp83 LIKE LINE OF gt_skipped.
          DATA lv_depth TYPE i.
                FIELD-SYMBOLS <temp84> LIKE LINE OF lt_path.
                DATA temp85 LIKE sy-tabix.
    lo_xml = zabapdoc_cl_adoc_einv_context=>xml_reader_create( xml ).
    DO.
      zabapdoc_cl_adoc_einv_context=>xml_reader_next( EXPORTING reader      = lo_xml
                                                      IMPORTING kind        = lv_kind
                                                                name        = lv_name
                                                                value       = lv_value
                                                                t_attribute = lt_attribute ).
      CASE lv_kind.
        WHEN zabapdoc_cl_adoc_einv_context=>cs_xml_node-open.
          IF lt_path IS INITIAL AND lv_name <> `CrossIndustryInvoice`.
            RAISE EXCEPTION TYPE zabapdoc_cx_adoc_einv_error
              EXPORTING
                val = |The root { lv_name } is not CrossIndustryInvoice|.
          ENDIF.
          INSERT lv_name INTO TABLE lt_path.
          IF lv_skip > 0.
            CONTINUE.
          ENDIF.
          " the path below the root
          lv_path = behind( path   = concat_lines_of( table = lt_path
                                                            sep   = `/` )
                                  prefix = `CrossIndustryInvoice` ).
          mt_attribute = lt_attribute.
          mv_path = lv_path.
          CLEAR mv_text.
          IF lv_path IS NOT INITIAL AND element( path = lv_path closing = abap_false ) = abap_false.
            temp83 = |/CrossIndustryInvoice/{ lv_path }|.
            INSERT temp83 INTO TABLE gt_skipped.
            lv_skip = lines( lt_path ).
          ENDIF.

        WHEN zabapdoc_cl_adoc_einv_context=>cs_xml_node-value.
          mv_text = mv_text && lv_value.

        WHEN zabapdoc_cl_adoc_einv_context=>cs_xml_node-close.
          lv_depth = lines( lt_path ).
          CASE lv_skip.
            WHEN 0.
              lv_path = behind( path   = concat_lines_of( table = lt_path
                                                          sep   = `/` )
                                prefix = `CrossIndustryInvoice` ).
              IF lv_path IS NOT INITIAL.
                mv_path = lv_path.
                mv_raw = mv_text.
                temp85 = sy-tabix.
                READ TABLE lt_path INDEX lv_depth ASSIGNING <temp84>.
                sy-tabix = temp85.
                IF sy-subrc <> 0.
                  ASSERT 1 = 0.
                ENDIF.
                mv_text = trim( name = <temp84>
                                text = mv_text ).
                element( path = lv_path closing = abap_true ).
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

    DATA temp86 TYPE string.
    IF first IS INITIAL.
      temp86 = second.
    ELSEIF second IS INITIAL.
      temp86 = first.
    ELSE.
      temp86 = |{ first }\n{ second }|.
    ENDIF.
    result = temp86.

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
        DATA temp87 LIKE LINE OF gt_skipped.
    DATA lv_dot TYPE i.
    lv_text = condense( mv_text ).
    number_read( ).
    TRY.
        result = lv_text.
      CATCH cx_sy_conversion_error.
        temp87 = |/CrossIndustryInvoice/{ mv_path } { mv_text }|.
        INSERT temp87 INTO TABLE gt_skipped.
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
    ELSEIF strlen( mv_raw ) - find( val = mv_raw sub = `.` ) - 1 > 2
       AND rule <> `BR-DEC-13` AND rule <> `BR-DEC-15`.
      " (these two compare the value)
      found( rule = rule
             term = term
             text = |The amount { lv_text } has white space behind it, which counts as decimals.| ).
    ENDIF.

  ENDMETHOD.

  METHOD found.

    DATA temp88 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
    DATA temp34 TYPE string.
    CLEAR temp88.
    temp88-rule = rule.
    temp88-severity = severity.
    temp88-term = term.
    IF name IS NOT INITIAL.
      temp34 = |/{ name }|.
    ELSE.
      CLEAR temp34.
    ENDIF.
    temp88-path = |/CrossIndustryInvoice/{ mv_path }| && temp34.
    temp88-text = text.
    INSERT temp88 INTO TABLE gt_finding.

  ENDMETHOD.

  METHOD number_read.

    INSERT mv_path INTO TABLE mt_number.
    IF NOT matches( val   = condense( mv_text )
                    regex = `[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)` ).
      found( rule = `XML-SCHEMA`
             text = |The text "{ mv_text }" is no number.| ).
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
        DATA temp89 TYPE string.
        DATA temp35 TYPE string.

    CASE mv_path.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/TypeCode`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/TypeCode`
        OR `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax/TypeCode`.
        mv_vat_scheme = to_upper( condense( mv_text ) ).
      WHEN `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/ApplicableTradeTax`.
        need_vat( category = mr_line->vat_category
                  rule     = `BR-CO-04`
                  term     = `BT-151` ).
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax`.
        IF mr_charge->charge = abap_true.
          temp89 = `BR-37`.
        ELSE.
          temp89 = `BR-32`.
        ENDIF.
        IF mr_charge->charge = abap_true.
          temp35 = `BT-102`.
        ELSE.
          temp35 = `BT-95`.
        ENDIF.
        need_vat( category = mr_charge->vat_category
                  rule     = temp89
                  term     = temp35 ).
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax`.
        need_vat( category = mr_vat->category
                  rule     = `BR-47`
                  term     = `BT-118` ).
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod`.
        IF ms_invoice-period_start IS INITIAL AND ms_invoice-period_end IS INITIAL.
          found( rule = `BR-CO-19`
                 term = `BG-14`
                 text = `The invoicing period has neither a start nor an end date.` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/BillingSpecifiedPeriod`.
        IF mr_line->period_start IS INITIAL AND mr_line->period_end IS INITIAL.
          found( rule = `BR-CO-20`
                 term = `BG-26`
                 text = |The period of line { mr_line->id } has neither a start nor an end date.| ).
        ENDIF.
      WHEN `ExchangedDocument/IssueDateTime/DateTimeString`.
        " the rule takes a date of the format 102 (YYYYMMDD) only
        IF ms_invoice-issue_date IS NOT INITIAL AND attr( `format` ) <> `102`.
          found( rule = `BR-03`
                 term = `BT-2`
                 text = |The issue date has the format "{ attr( `format` ) }", not 102.| ).
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD other_means.

    DATA temp90 LIKE LINE OF gt_skipped.
    temp90 = |/CrossIndustryInvoice/{ mv_path } { code }|.
    INSERT temp90 INTO TABLE gt_skipped.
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
        DATA temp91 TYPE string.
        DATA temp36 TYPE string.
        DATA temp92 TYPE string.
        DATA temp37 TYPE string.

    " the model holds a number, never a missing one - so it is seen here
    CASE mv_path.
      WHEN `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem`.
        need( name = `SpecifiedLineTradeDelivery/BilledQuantity`
              rule = `BR-22`
              term = `BT-129`
              text = |Line { mr_line->id } has no quantity.| ).
        need( name = `SpecifiedLineTradeSettlement/SpecifiedTradeSettlementLineMonetarySummation/LineTotalAmount`
              rule = `BR-24`
              term = `BT-131`
              text = |Line { mr_line->id } has no net amount.| ).
        need( name = `SpecifiedLineTradeAgreement/NetPriceProductTradePrice/ChargeAmount`
              rule = `BR-26`
              term = `BT-146`
              text = |Line { mr_line->id } has no net price.| ).
      WHEN `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge`.
        IF mr_line_charge->charge = abap_true.
          temp91 = `BR-43`.
        ELSE.
          temp91 = `BR-41`.
        ENDIF.
        IF mr_line_charge->charge = abap_true.
          temp36 = `BT-141`.
        ELSE.
          temp36 = `BT-136`.
        ENDIF.
        need( name = `ActualAmount`
              rule = temp91
              term = temp36
              text = |An allowance or a charge of line { mr_line->id } has no amount.| ).
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge`.
        IF mr_charge->charge = abap_true.
          temp92 = `BR-36`.
        ELSE.
          temp92 = `BR-31`.
        ENDIF.
        IF mr_charge->charge = abap_true.
          temp37 = `BT-99`.
        ELSE.
          temp37 = `BT-92`.
        ENDIF.
        need( name = `ActualAmount`
              rule = temp92
              term = temp37
              text = `An allowance or a charge of the document has no amount.` ).
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax`.
        need( name = `BasisAmount`
              rule = `BR-45`
              term = `BT-116`
              text = `A row of the VAT breakdown has no taxable amount.` ).
        need( name = `CalculatedAmount`
              rule = `BR-46`
              term = `BT-117`
              text = `A row of the VAT breakdown has no tax amount.` ).
        " not subject to VAT: no rate needed
        IF mr_vat->category <> `O`.
          need( name = `RateApplicablePercent`
                rule = `BR-48`
                term = `BT-119`
                text = `A row of the VAT breakdown has no rate.` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation`.
        need( name = `LineTotalAmount`
              rule = `BR-12`
              term = `BT-106`
              text = `The sum of the line net amounts is missing.` ).
        need( name = `TaxBasisTotalAmount`
              rule = `BR-13`
              term = `BT-109`
              text = `The total without VAT is missing.` ).
        need( name = `GrandTotalAmount`
              rule = `BR-14`
              term = `BT-112`
              text = `The total with VAT is missing.` ).
        need( name = `DuePayableAmount`
              rule = `BR-15`
              term = `BT-115`
              text = `The amount due is missing.` ).
    ENDCASE.

  ENDMETHOD.

  METHOD to_decimal.

    " a variable in between: a failed conversion of the result of a call may not be catchable
    DATA lv_text TYPE string.
        DATA temp93 LIKE LINE OF gt_skipped.
    lv_text = condense( mv_text ).
    number_read( ).
    TRY.
        result = lv_text.
      CATCH cx_sy_conversion_error.
        temp93 = |/CrossIndustryInvoice/{ mv_path } { mv_text }|.
        INSERT temp93 INTO TABLE gt_skipped.
    ENDTRY.

  ENDMETHOD.

  METHOD to_date.

    DATA lv_text TYPE string.
    DATA temp94 LIKE LINE OF gt_skipped.
    DATA temp95 TYPE string.
    lv_text = condense( mv_text ).
    IF strlen( lv_text ) = 8 AND lv_text CO `0123456789` AND is_date( lv_text ) = abap_true.
      result = lv_text.
      RETURN.
    ENDIF.
    temp94 = |/CrossIndustryInvoice/{ mv_path } { mv_text }|.
    INSERT temp94 INTO TABLE gt_skipped.
    " CII-DT-097 is about a udt:DateTimeString of the format 102 and compares with a pattern:
    " it lets a 30 February pass
    IF attr( `format` ) = `102`
AND NOT matches( val = lv_text regex = `[0-9]{4}(0[1-9]|1[0-2])(0[1-9]|[12][0-9]|3[01])` )
AND mv_path NS `TaxPointDate/` AND mv_path NS `FormattedIssueDateTime/`.
      temp95 = zabapdoc_cl_adoc_einv=>severity-error.
    ELSE.
      temp95 = zabapdoc_cl_adoc_einv=>severity-warning.
    ENDIF.
    found( rule     = `CII-DT-097`
           severity = temp95
           text     = |The text "{ mv_text }" is no date YYYYMMDD.| ).

  ENDMETHOD.

  METHOD is_date.

    DATA temp96 TYPE i.
    DATA lv_year LIKE temp96.
    DATA temp97 TYPE i.
    DATA lv_month LIKE temp97.
    DATA temp98 TYPE i.
    DATA lv_day LIKE temp98.
    DATA lv_leap TYPE abap_bool.
    DATA temp1 TYPE xsdboolean.
    DATA temp99 TYPE i.
        DATA temp38 TYPE i.
    DATA lv_last LIKE temp99.
    DATA temp2 TYPE xsdboolean.
    temp96 = substring( val = digits off = 0 len = 4 ).
    lv_year = temp96.
    temp97 = substring( val = digits off = 4 len = 2 ).
    lv_month = temp97.
    temp98 = substring( val = digits off = 6 len = 2 ).
    lv_day = temp98.
    temp1 = boolc( lv_year MOD 400 = 0 OR ( lv_year MOD 4 = 0 AND lv_year MOD 100 <> 0 ) ).
    lv_leap = temp1.
    CASE lv_month.
      WHEN 2.
        IF lv_leap = abap_true.
          temp38 = 29.
        ELSE.
          temp38 = 28.
        ENDIF.
        temp99 = temp38.
      WHEN 4 OR 6 OR 9 OR 11.
        temp99 = 30.
      WHEN OTHERS.
        temp99 = 31.
    ENDCASE.
    lv_last = temp99.

    temp2 = boolc( lv_year > 0 AND lv_month BETWEEN 1 AND 12 AND lv_day BETWEEN 1 AND lv_last ).
    result = temp2.

  ENDMETHOD.

  METHOD to_bool.

    DATA lv_text TYPE string.
    DATA temp3 TYPE xsdboolean.
    lv_text = condense( mv_text ).
    temp3 = boolc( lv_text = `true` OR lv_text = `1` ).
    result = temp3.

  ENDMETHOD.

  METHOD element.

    CONSTANTS lc_agreement  TYPE string VALUE `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement`.
    CONSTANTS lc_delivery   TYPE string VALUE `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery`.
    CONSTANTS lc_settlement TYPE string VALUE `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement`.
    CONSTANTS lc_line       TYPE string VALUE `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem`.
    DATA lv_rest TYPE string.
    DATA temp100 TYPE string_table.
    DATA temp39 LIKE LINE OF temp100.
    DATA temp40 LIKE LINE OF temp100.
    DATA temp41 LIKE LINE OF temp100.
    DATA temp42 LIKE LINE OF temp100.
    DATA temp43 LIKE LINE OF temp100.
    DATA lt_party LIKE temp100.
    DATA lv_party LIKE LINE OF lt_party.
      DATA lv_index LIKE sy-tabix.
          DATA temp102 LIKE REF TO ms_ship_to.
DATA temp44 LIKE REF TO ms_invoice-payee.
DATA temp3 LIKE REF TO ms_invoice-tax_representative.
DATA temp1 LIKE REF TO ms_invoice-buyer.
DATA temp7 LIKE REF TO ms_invoice-seller.
DATA temp4 LIKE mr_party.
            FIELD-SYMBOLS <temp103> LIKE LINE OF ms_ship_to-t_id.
            DATA temp104 LIKE sy-tabix.
        DATA temp5 TYPE xsdboolean.
    DATA temp105 TYPE string.
    DATA lv_value LIKE temp105.
    DATA lv_last_note TYPE i.
    DATA lv_last_preceding TYPE i.
          FIELD-SYMBOLS <temp106> LIKE LINE OF ms_invoice-t_note.
          DATA temp107 LIKE sy-tabix.
          FIELD-SYMBOLS <temp45> LIKE LINE OF ms_invoice-t_note.
          DATA temp46 LIKE sy-tabix.
          FIELD-SYMBOLS <temp108> LIKE LINE OF ms_invoice-t_note.
          DATA temp109 LIKE sy-tabix.
              DATA temp110 LIKE LINE OF gt_skipped.
        DATA temp111 TYPE zabapdoc_cl_adoc_einv=>ty_s_attachment-id.
        DATA temp112 TYPE zabapdoc_cl_adoc_einv=>ty_s_attachment-uri.
        DATA temp113 TYPE string.
        DATA temp114 TYPE zabapdoc_cl_adoc_einv=>ty_s_attachment-description.
        DATA temp115 TYPE string.
        DATA temp116 TYPE zabapdoc_cl_adoc_einv=>ty_s_card-number.
        DATA temp117 TYPE zabapdoc_cl_adoc_einv=>ty_s_card-holder.
        DATA temp118 TYPE zabapdoc_cl_adoc_einv=>ty_s_mandate-debited_account.
        DATA temp119 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice-tax_point_code.
          DATA temp120 TYPE string.
          DATA temp47 TYPE string.
          DATA temp121 TYPE string.
          DATA temp48 TYPE string.
        DATA temp122 TYPE zabapdoc_cl_adoc_einv=>ty_s_mandate-id.
          FIELD-SYMBOLS <temp123> LIKE LINE OF ms_invoice-t_preceding.
          DATA temp124 LIKE sy-tabix.
          FIELD-SYMBOLS <temp125> LIKE LINE OF ms_invoice-t_preceding.
          DATA temp126 LIKE sy-tabix.
        DATA temp127 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice-accounting_ref.

    result = abap_true.

    " a line
    IF path = lc_line.
      IF closing = abap_false.
        INSERT INITIAL LINE INTO TABLE ms_invoice-t_line REFERENCE INTO mr_line.
      ENDIF.
      RETURN.
    ENDIF.
    lv_rest = behind( path   = path
                            prefix = lc_line ).
    IF lv_rest IS NOT INITIAL.
      result = line_element( path = lv_rest closing = closing ).
      RETURN.
    ENDIF.

    " the parties
    CLEAR temp100.
    temp39 = |{ lc_agreement }/SellerTradeParty|.
    INSERT temp39 INTO TABLE temp100.
    temp40 = |{ lc_agreement }/BuyerTradeParty|.
    INSERT temp40 INTO TABLE temp100.
    temp41 = |{ lc_agreement }/SellerTaxRepresentativeTradeParty|.
    INSERT temp41 INTO TABLE temp100.
    temp42 = |{ lc_settlement }/PayeeTradeParty|.
    INSERT temp42 INTO TABLE temp100.
    temp43 = |{ lc_delivery }/ShipToTradeParty|.
    INSERT temp43 INTO TABLE temp100.
    lt_party = temp100.
    LOOP AT lt_party INTO lv_party.
      lv_index = sy-tabix.
      IF path = lv_party.
        IF closing = abap_false.
          GET REFERENCE OF ms_ship_to INTO temp102.
GET REFERENCE OF ms_invoice-payee INTO temp44.
GET REFERENCE OF ms_invoice-tax_representative INTO temp3.
GET REFERENCE OF ms_invoice-buyer INTO temp1.
GET REFERENCE OF ms_invoice-seller INTO temp7.
CASE lv_index.
  WHEN 1.
    temp4 = temp7.
  WHEN 2.
    temp4 = temp1.
  WHEN 3.
    temp4 = temp3.
  WHEN 4.
    temp4 = temp44.
  WHEN OTHERS.
    temp4 = temp102.
ENDCASE.
mr_party = temp4.
        ELSEIF lv_index = 5.
          ms_invoice-delivery-party_name = ms_ship_to-name.
          ms_invoice-delivery-address    = ms_ship_to-address.
          IF ms_ship_to-t_id IS NOT INITIAL.
            temp104 = sy-tabix.
            READ TABLE ms_ship_to-t_id INDEX 1 ASSIGNING <temp103>.
            sy-tabix = temp104.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            ms_invoice-delivery-location_id = <temp103>.
          ENDIF.
        ENDIF.
        RETURN.
      ENDIF.
      lv_rest = behind( path   = path
                        prefix = lv_party ).
      IF lv_rest IS NOT INITIAL.
        temp5 = boolc( lv_index = 5 ).
        result = party_element( path    = lv_rest
                                closing = closing
                                ship_to = temp5 ).
        RETURN.
      ENDIF.
    ENDLOOP.

    " what is opened: the rows of repeated groups
    IF closing = abap_false.
      CASE path.
        WHEN `ExchangedDocument/IncludedNote`.
          INSERT INITIAL LINE INTO TABLE ms_invoice-t_note.
        WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/AdditionalReferencedDocument`.
          CLEAR: ms_document, mv_doc_type, mv_doc_scheme.
        WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount`.
          INSERT INITIAL LINE INTO TABLE ms_invoice-payment-t_account REFERENCE INTO mr_account.
        WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeeSpecifiedCreditorFinancialInstitution`.
          " the bank of the account before it - or of an account of its own
          IF mr_account IS NOT BOUND OR mr_account->provider_id IS NOT INITIAL.
            INSERT INITIAL LINE INTO TABLE ms_invoice-payment-t_account REFERENCE INTO mr_account.
          ENDIF.
        WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax`.
          INSERT INITIAL LINE INTO TABLE ms_invoice-t_vat REFERENCE INTO mr_vat.
        WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge`.
          INSERT INITIAL LINE INTO TABLE ms_invoice-t_allowance_charge REFERENCE INTO mr_charge.
        WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument`.
          INSERT INITIAL LINE INTO TABLE ms_invoice-t_preceding.
      ENDCASE.
    ENDIF.

    " what closes: the values
    IF closing = abap_true.
      temp105 = mv_text.
    ELSE.
      CLEAR temp105.
    ENDIF.
    lv_value = temp105.
    lv_last_note = lines( ms_invoice-t_note ).
    lv_last_preceding = lines( ms_invoice-t_preceding ).

    CASE path.
      " the containers
      WHEN `ExchangedDocumentContext`
        OR `ExchangedDocumentContext/BusinessProcessSpecifiedDocumentContextParameter`
        OR `ExchangedDocumentContext/GuidelineSpecifiedDocumentContextParameter`
        OR `ExchangedDocument`
        OR `ExchangedDocument/IssueDateTime`
        OR `ExchangedDocument/IncludedNote`
        OR `SupplyChainTradeTransaction`
        OR lc_agreement
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerOrderReferencedDocument`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/ContractReferencedDocument`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SpecifiedProcuringProject`
        OR lc_delivery
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ActualDeliverySupplyChainEvent`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ActualDeliverySupplyChainEvent/OccurrenceDateTime`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/DespatchAdviceReferencedDocument`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ReceivingAdviceReferencedDocument`
        OR lc_settlement
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/ApplicableTradeSettlementFinancialCard`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayerPartyDebtorFinancialAccount`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeeSpecifiedCreditorFinancialInstitution`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/TaxPointDate`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/StartDateTime`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/EndDateTime`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ChargeIndicator`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/DueDateDateTime`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument/FormattedIssueDateTime`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ReceivableSpecifiedTradeAccountingAccount`.
        " nothing to take over

      " the document
      WHEN `ExchangedDocumentContext/BusinessProcessSpecifiedDocumentContextParameter/ID`.
        ms_invoice-business_process = lv_value.
      WHEN `ExchangedDocumentContext/GuidelineSpecifiedDocumentContextParameter/ID`.
        ms_invoice-specification_id = lv_value.
      WHEN `ExchangedDocument/ID`.
        ms_invoice-number = lv_value.
      WHEN `ExchangedDocument/TypeCode`.
        ms_invoice-type_code = lv_value.
      WHEN `ExchangedDocument/IssueDateTime/DateTimeString`.
        IF closing = abap_true.
          ms_invoice-issue_date = to_date( ).
        ENDIF.
      WHEN `ExchangedDocument/IncludedNote/Content`.
        IF closing = abap_true.
          temp107 = sy-tabix.
          READ TABLE ms_invoice-t_note INDEX lv_last_note ASSIGNING <temp106>.
          sy-tabix = temp107.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp46 = sy-tabix.
          READ TABLE ms_invoice-t_note INDEX lv_last_note ASSIGNING <temp45>.
          sy-tabix = temp46.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp106>-text = join( first  = <temp45>-text
                                                         second = lv_value ).
        ENDIF.
      WHEN `ExchangedDocument/IncludedNote/SubjectCode`.
        IF closing = abap_true.
          temp109 = sy-tabix.
          READ TABLE ms_invoice-t_note INDEX lv_last_note ASSIGNING <temp108>.
          sy-tabix = temp109.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp108>-subject_code = lv_value.
        ENDIF.

      " the agreement
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerReference`.
        ms_invoice-buyer_reference = lv_value.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerOrderReferencedDocument/IssuerAssignedID`.
        ms_invoice-sales_order_ref = lv_value.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerOrderReferencedDocument/IssuerAssignedID`.
        ms_invoice-order_ref = lv_value.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/ContractReferencedDocument/IssuerAssignedID`.
        ms_invoice-contract_ref = lv_value.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SpecifiedProcuringProject/ID`.
        ms_invoice-project_ref = lv_value.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SpecifiedProcuringProject/Name`.
        " the model holds the identifier of the project only (BT-11)
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/AdditionalReferencedDocument`.
        IF closing = abap_true.
          CASE mv_doc_type.
            WHEN `916`.
              INSERT ms_document INTO TABLE ms_invoice-t_attachment.
            WHEN `50`.
              ms_invoice-tender_ref = ms_document-id.
            WHEN `130`.
              CLEAR ms_invoice-object_id.
              ms_invoice-object_id-id = ms_document-id.
              ms_invoice-object_id-scheme = mv_doc_scheme.
            WHEN OTHERS.
              temp110 = |/CrossIndustryInvoice/{ path } { mv_doc_type }|.
              INSERT temp110 INTO TABLE gt_skipped.
          ENDCASE.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/AdditionalReferencedDocument/IssuerAssignedID`.
        IF closing = abap_true.
          temp111 = lv_value.
        ELSE.
          temp111 = ms_document-id.
        ENDIF.
        ms_document-id = temp111.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/AdditionalReferencedDocument/URIID`.
        IF closing = abap_true.
          temp112 = lv_value.
        ELSE.
          temp112 = ms_document-uri.
        ENDIF.
        ms_document-uri = temp112.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/AdditionalReferencedDocument/TypeCode`.
        IF closing = abap_true.
          temp113 = lv_value.
        ELSE.
          temp113 = mv_doc_type.
        ENDIF.
        mv_doc_type = temp113.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/AdditionalReferencedDocument/Name`.
        IF closing = abap_true.
          temp114 = lv_value.
        ELSE.
          temp114 = ms_document-description.
        ENDIF.
        ms_document-description = temp114.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/AdditionalReferencedDocument/ReferenceTypeCode`.
        IF closing = abap_true.
          temp115 = lv_value.
        ELSE.
          temp115 = mv_doc_scheme.
        ENDIF.
        mv_doc_scheme = temp115.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/AdditionalReferencedDocument/AttachmentBinaryObject`.
        IF closing = abap_true.
          ms_document-mime_code = attr( `mimeCode` ).
          ms_document-filename  = attr( `filename` ).
          ms_document-content   = zabapdoc_cl_adoc_einv_context=>conv_decode_x_base64( condense( lv_value ) ).
        ENDIF.

      " the delivery
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ActualDeliverySupplyChainEvent/OccurrenceDateTime/DateTimeString`.
        IF closing = abap_true.
          ms_invoice-delivery-date = to_date( ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/DespatchAdviceReferencedDocument/IssuerAssignedID`.
        ms_invoice-despatch_advice_ref = lv_value.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeDelivery/ReceivingAdviceReferencedDocument/IssuerAssignedID`.
        ms_invoice-receiving_advice_ref = lv_value.

      " the settlement
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/CreditorReferenceID`.
        ms_invoice-payment-mandate-creditor_id = lv_value.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/PaymentReference`.
        ms_invoice-payment-remittance = lv_value.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/TaxCurrencyCode`.
        ms_invoice-tax_currency = lv_value.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceCurrencyCode`.
        ms_invoice-currency = lv_value.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/TypeCode`.
        IF closing = abap_true AND ms_invoice-payment-means_code IS INITIAL.
          ms_invoice-payment-means_code = lv_value.
        ELSEIF closing = abap_true AND ms_invoice-payment-means_code <> lv_value.
          " the model has one payment means: another one is not taken over
          other_means( lv_value ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/Information`.
        IF closing = abap_true AND ms_invoice-payment-means_text IS INITIAL.
          ms_invoice-payment-means_text = lv_value.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/ApplicableTradeSettlementFinancialCard/ID`.
        IF closing = abap_true.
          temp116 = lv_value.
        ELSE.
          temp116 = ms_invoice-payment-card-number.
        ENDIF.
        ms_invoice-payment-card-number = temp116.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/ApplicableTradeSettlementFinancialCard/CardholderName`.
        IF closing = abap_true.
          temp117 = lv_value.
        ELSE.
          temp117 = ms_invoice-payment-card-holder.
        ENDIF.
        ms_invoice-payment-card-holder = temp117.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayerPartyDebtorFinancialAccount/IBANID`.
        IF closing = abap_true.
          temp118 = lv_value.
        ELSE.
          temp118 = ms_invoice-payment-mandate-debited_account.
        ENDIF.
        ms_invoice-payment-mandate-debited_account = temp118.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount/IBANID`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount/ProprietaryID`.
        IF closing = abap_true.
          mr_account->id = lv_value.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeePartyCreditorFinancialAccount/AccountName`.
        IF closing = abap_true.
          mr_account->name = lv_value.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementPaymentMeans/PayeeSpecifiedCreditorFinancialInstitution/BICID`.
        IF closing = abap_true.
          mr_account->provider_id = lv_value.
        ENDIF.

      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/CalculatedAmount`.
        IF closing = abap_true.
          mr_vat->tax_amount = to_amount( rule = `BR-DEC-20`
                                          term = `BT-117` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/TypeCode`
        OR `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/TypeCode`.
        " VAT - the only tax of the model
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/ExemptionReason`.
        IF closing = abap_true.
          mr_vat->exemption_reason = lv_value.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/BasisAmount`.
        IF closing = abap_true.
          mr_vat->taxable_amount = to_amount( rule = `BR-DEC-19`
                                              term = `BT-116` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/CategoryCode`.
        IF closing = abap_true.
          mr_vat->category = lv_value.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/ExemptionReasonCode`.
        IF closing = abap_true.
          mr_vat->exemption_code = lv_value.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/TaxPointDate/DateString`.
        IF closing = abap_true.
          ms_invoice-tax_point_date = to_date( ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/DueDateTypeCode`.
        IF closing = abap_true.
          temp119 = lv_value.
        ELSE.
          temp119 = ms_invoice-tax_point_code.
        ENDIF.
        ms_invoice-tax_point_code = temp119.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ApplicableTradeTax/RateApplicablePercent`.
        IF closing = abap_true.
          mr_vat->rate = to_decimal( ).
        ENDIF.

      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/StartDateTime/DateTimeString`.
        IF closing = abap_true.
          ms_invoice-period_start = to_date( ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/BillingSpecifiedPeriod/EndDateTime/DateTimeString`.
        IF closing = abap_true.
          ms_invoice-period_end = to_date( ).
        ENDIF.

      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ChargeIndicator/Indicator`.
        IF closing = abap_true.
          mr_charge->charge = to_bool( ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CalculationPercent`.
        IF closing = abap_true.
          mr_charge->percent = to_decimal( ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/BasisAmount`.
        IF closing = abap_true.
          IF mr_charge->charge = abap_true.
            temp120 = `BR-DEC-06`.
          ELSE.
            temp120 = `BR-DEC-02`.
          ENDIF.
          IF mr_charge->charge = abap_true.
            temp47 = `BT-100`.
          ELSE.
            temp47 = `BT-93`.
          ENDIF.
          mr_charge->base_amount = to_amount( rule = temp120
                                              term = temp47 ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ActualAmount`.
        IF closing = abap_true.
          IF mr_charge->charge = abap_true.
            temp121 = `BR-DEC-05`.
          ELSE.
            temp121 = `BR-DEC-01`.
          ENDIF.
          IF mr_charge->charge = abap_true.
            temp48 = `BT-99`.
          ELSE.
            temp48 = `BT-92`.
          ENDIF.
          mr_charge->amount = to_amount( rule = temp121
                                         term = temp48 ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/ReasonCode`.
        IF closing = abap_true.
          mr_charge->reason_code = lv_value.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/Reason`.
        IF closing = abap_true.
          mr_charge->reason = lv_value.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/CategoryCode`.
        IF closing = abap_true.
          mr_charge->vat_category = lv_value.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeAllowanceCharge/CategoryTradeTax/RateApplicablePercent`.
        IF closing = abap_true.
          mr_charge->vat_rate = to_decimal( ).
        ENDIF.

      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/Description`.
        IF closing = abap_true.
          ms_invoice-payment-terms = join( first  = ms_invoice-payment-terms
                                           second = lv_value ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/DueDateDateTime/DateTimeString`.
        IF closing = abap_true.
          ms_invoice-due_date = to_date( ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradePaymentTerms/DirectDebitMandateID`.
        IF closing = abap_true.
          temp122 = lv_value.
        ELSE.
          temp122 = ms_invoice-payment-mandate-id.
        ENDIF.
        ms_invoice-payment-mandate-id = temp122.

      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/LineTotalAmount`.
        IF closing = abap_true.
          ms_invoice-totals-line_total = to_amount( rule = `BR-DEC-09`
                                                    term = `BT-106` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/ChargeTotalAmount`.
        IF closing = abap_true.
          ms_invoice-totals-charge_total = to_amount( rule = `BR-DEC-11`
                                                      term = `BT-108` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/AllowanceTotalAmount`.
        IF closing = abap_true.
          ms_invoice-totals-allowance_total = to_amount( rule = `BR-DEC-10`
                                                         term = `BT-107` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TaxBasisTotalAmount`.
        IF closing = abap_true.
          ms_invoice-totals-net_total = to_amount( rule = `BR-DEC-12`
                                                   term = `BT-109` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TaxTotalAmount`.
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
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/RoundingAmount`.
        IF closing = abap_true.
          ms_invoice-totals-rounding = to_amount( rule = `BR-DEC-17`
                                                  term = `BT-114` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/GrandTotalAmount`.
        IF closing = abap_true.
          ms_invoice-totals-gross_total = to_amount( rule = `BR-DEC-14`
                                                     term = `BT-112` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/TotalPrepaidAmount`.
        IF closing = abap_true.
          ms_invoice-totals-paid = to_amount( rule = `BR-DEC-16`
                                              term = `BT-113` ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/SpecifiedTradeSettlementHeaderMonetarySummation/DuePayableAmount`.
        IF closing = abap_true.
          ms_invoice-totals-due = to_amount( rule = `BR-DEC-18`
                                             term = `BT-115` ).
        ENDIF.

      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument/IssuerAssignedID`.
        IF closing = abap_true.
          temp124 = sy-tabix.
          READ TABLE ms_invoice-t_preceding INDEX lv_last_preceding ASSIGNING <temp123>.
          sy-tabix = temp124.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp123>-number = lv_value.
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument/FormattedIssueDateTime/DateTimeString`.
        IF closing = abap_true.
          temp126 = sy-tabix.
          READ TABLE ms_invoice-t_preceding INDEX lv_last_preceding ASSIGNING <temp125>.
          sy-tabix = temp126.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp125>-issue_date = to_date( ).
        ENDIF.
      WHEN `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/ReceivableSpecifiedTradeAccountingAccount/ID`.
        IF closing = abap_true.
          temp127 = lv_value.
        ELSE.
          temp127 = ms_invoice-accounting_ref.
        ENDIF.
        ms_invoice-accounting_ref = temp127.

      WHEN OTHERS.
        result = abap_false.
    ENDCASE.

  ENDMETHOD.

  METHOD party_element.
    DATA temp128 TYPE string.
    DATA lv_value LIKE temp128.
          DATA temp129 TYPE zabapdoc_cl_adoc_einv=>ty_s_id.
              DATA temp130 LIKE LINE OF gt_skipped.

    result = abap_true.
    IF closing = abap_true.
      temp128 = mv_text.
    ELSE.
      CLEAR temp128.
    ENDIF.
    lv_value = temp128.

    " a deliver-to party has a location, a name and an address
    IF ship_to = abap_true AND path <> `ID` AND path <> `GlobalID` AND path <> `Name`
       AND behind( path = |X/{ path }| prefix = `X/PostalTradeAddress` ) IS INITIAL
       AND path <> `PostalTradeAddress`.
      result = abap_false.
      RETURN.
    ENDIF.

    CASE path.
      WHEN `SpecifiedLegalOrganization`
        OR `DefinedTradeContact`
        OR `DefinedTradeContact/TelephoneUniversalCommunication`
        OR `DefinedTradeContact/EmailURIUniversalCommunication`
        OR `PostalTradeAddress`
        OR `URIUniversalCommunication`
        OR `SpecifiedTaxRegistration`.
        " nothing to take over
      WHEN `ID` OR `GlobalID`.
        IF closing = abap_true.
          CLEAR temp129.
          temp129-id = lv_value.
          temp129-scheme = attr( `schemeID` ).
          INSERT temp129 INTO TABLE mr_party->t_id.
        ENDIF.
      WHEN `Name`.
        IF closing = abap_true.
          mr_party->name = lv_value.
        ENDIF.
      WHEN `Description`.
        IF closing = abap_true.
          mr_party->legal_info = lv_value.
        ENDIF.
      WHEN `SpecifiedLegalOrganization/ID`.
        IF closing = abap_true.
          CLEAR mr_party->legal_id.
          mr_party->legal_id-id = lv_value.
          mr_party->legal_id-scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `SpecifiedLegalOrganization/TradingBusinessName`.
        IF closing = abap_true.
          mr_party->trading_name = lv_value.
        ENDIF.
      WHEN `DefinedTradeContact/PersonName`.
        IF closing = abap_true.
          mr_party->contact-name = lv_value.
        ENDIF.
      WHEN `DefinedTradeContact/DepartmentName`.
        " the contact point (BT-41) may be a department; a person's name comes first
        IF closing = abap_true AND mr_party->contact-name IS INITIAL.
          mr_party->contact-name = lv_value.
        ENDIF.
      WHEN `DefinedTradeContact/TelephoneUniversalCommunication/CompleteNumber`.
        IF closing = abap_true.
          mr_party->contact-phone = lv_value.
        ENDIF.
      WHEN `DefinedTradeContact/EmailURIUniversalCommunication/URIID`.
        IF closing = abap_true.
          mr_party->contact-email = lv_value.
        ENDIF.
      WHEN `PostalTradeAddress/PostcodeCode`.
        IF closing = abap_true.
          mr_party->address-post_code = lv_value.
        ENDIF.
      WHEN `PostalTradeAddress/LineOne`.
        IF closing = abap_true.
          mr_party->address-line1 = lv_value.
        ENDIF.
      WHEN `PostalTradeAddress/LineTwo`.
        IF closing = abap_true.
          mr_party->address-line2 = lv_value.
        ENDIF.
      WHEN `PostalTradeAddress/LineThree`.
        IF closing = abap_true.
          mr_party->address-line3 = lv_value.
        ENDIF.
      WHEN `PostalTradeAddress/CityName`.
        IF closing = abap_true.
          mr_party->address-city = lv_value.
        ENDIF.
      WHEN `PostalTradeAddress/CountryID`.
        IF closing = abap_true.
          mr_party->address-country = lv_value.
        ENDIF.
      WHEN `PostalTradeAddress/CountrySubDivisionName`.
        IF closing = abap_true.
          mr_party->address-subdivision = lv_value.
        ENDIF.
      WHEN `URIUniversalCommunication/URIID`.
        IF closing = abap_true.
          CLEAR mr_party->electronic_address.
          mr_party->electronic_address-id = lv_value.
          mr_party->electronic_address-scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `SpecifiedTaxRegistration/ID`.
        IF closing = abap_true.
          CASE attr( `schemeID` ).
            WHEN `VA`.
              mr_party->vat_id = lv_value.
            WHEN `FC`.
              mr_party->tax_id = lv_value.
            WHEN OTHERS.
              temp130 = |/CrossIndustryInvoice/{ mv_path } { attr( `schemeID` ) }|.
              INSERT temp130 INTO TABLE gt_skipped.
          ENDCASE.
        ENDIF.
      WHEN OTHERS.
        result = abap_false.
    ENDCASE.

  ENDMETHOD.

  METHOD line_element.
    DATA temp131 TYPE string.
    DATA lv_value LIKE temp131.
    DATA lv_attribute TYPE i.
    DATA lv_class TYPE i.
        DATA temp132 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-id.
        DATA temp133 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-note.
        DATA temp134 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-seller_item_id.
        DATA temp135 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-buyer_item_id.
        DATA temp136 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-name.
        DATA temp137 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-description.
          FIELD-SYMBOLS <temp138> LIKE LINE OF mr_line->t_attribute.
          DATA temp139 LIKE sy-tabix.
          FIELD-SYMBOLS <temp140> LIKE LINE OF mr_line->t_attribute.
          DATA temp141 LIKE sy-tabix.
          FIELD-SYMBOLS <temp49> LIKE LINE OF mr_line->t_classification.
          DATA temp50 LIKE sy-tabix.
          FIELD-SYMBOLS <temp51> LIKE LINE OF mr_line->t_classification.
          DATA temp52 LIKE sy-tabix.
          FIELD-SYMBOLS <temp53> LIKE LINE OF mr_line->t_classification.
          DATA temp54 LIKE sy-tabix.
          FIELD-SYMBOLS <temp55> LIKE LINE OF mr_line->t_classification.
          DATA temp56 LIKE sy-tabix.
        DATA temp142 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-origin_country.
        DATA temp143 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-order_line_ref.
        DATA temp144 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-vat_category.
          DATA temp145 TYPE string.
          DATA temp57 TYPE string.
          DATA temp146 TYPE string.
          DATA temp58 TYPE string.
        DATA temp147 TYPE zabapdoc_cl_adoc_einv=>ty_s_line_allowance_charge-reason_code.
        DATA temp148 TYPE zabapdoc_cl_adoc_einv=>ty_s_line_allowance_charge-reason.
            DATA temp149 LIKE LINE OF gt_skipped.
        DATA temp150 TYPE zabapdoc_cl_adoc_einv=>ty_s_attachment-id.
        DATA temp151 TYPE string.
        DATA temp152 TYPE string.
        DATA temp153 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-accounting_ref.

    result = abap_true.
    IF closing = abap_true.
      temp131 = mv_text.
    ELSE.
      CLEAR temp131.
    ENDIF.
    lv_value = temp131.

    IF closing = abap_false.
      CASE path.
        WHEN `SpecifiedTradeProduct/ApplicableProductCharacteristic`.
          INSERT INITIAL LINE INTO TABLE mr_line->t_attribute.
        WHEN `SpecifiedTradeProduct/DesignatedProductClassification`.
          INSERT INITIAL LINE INTO TABLE mr_line->t_classification.
        WHEN `SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge`.
          INSERT INITIAL LINE INTO TABLE mr_line->t_allowance_charge REFERENCE INTO mr_line_charge.
        WHEN `SpecifiedLineTradeSettlement/AdditionalReferencedDocument`.
          CLEAR: ms_document, mv_doc_type, mv_doc_scheme.
      ENDCASE.
    ENDIF.
    lv_attribute = lines( mr_line->t_attribute ).
    lv_class = lines( mr_line->t_classification ).

    CASE path.
      WHEN `AssociatedDocumentLineDocument`
        OR `AssociatedDocumentLineDocument/IncludedNote`
        OR `SpecifiedTradeProduct`
        OR `SpecifiedTradeProduct/ApplicableProductCharacteristic`
        OR `SpecifiedTradeProduct/DesignatedProductClassification`
        OR `SpecifiedTradeProduct/OriginTradeCountry`
        OR `SpecifiedLineTradeAgreement`
        OR `SpecifiedLineTradeAgreement/BuyerOrderReferencedDocument`
        OR `SpecifiedLineTradeAgreement/GrossPriceProductTradePrice`
        OR `SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge`
        OR `SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/ChargeIndicator`
        OR `SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/ChargeIndicator/Indicator`
        OR `SpecifiedLineTradeAgreement/NetPriceProductTradePrice`
        OR `SpecifiedLineTradeDelivery`
        OR `SpecifiedLineTradeSettlement`
        OR `SpecifiedLineTradeSettlement/ApplicableTradeTax`
        OR `SpecifiedLineTradeSettlement/ApplicableTradeTax/TypeCode`
        OR `SpecifiedLineTradeSettlement/BillingSpecifiedPeriod`
        OR `SpecifiedLineTradeSettlement/BillingSpecifiedPeriod/StartDateTime`
        OR `SpecifiedLineTradeSettlement/BillingSpecifiedPeriod/EndDateTime`
        OR `SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge`
        OR `SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/ChargeIndicator`
        OR `SpecifiedLineTradeSettlement/SpecifiedTradeSettlementLineMonetarySummation`
        OR `SpecifiedLineTradeSettlement/ReceivableSpecifiedTradeAccountingAccount`.
        " nothing to take over; the discount of the gross price is an allowance

      WHEN `AssociatedDocumentLineDocument/LineID`.
        IF closing = abap_true.
          temp132 = lv_value.
        ELSE.
          temp132 = mr_line->id.
        ENDIF.
        mr_line->id = temp132.
      WHEN `AssociatedDocumentLineDocument/IncludedNote/Content`.
        IF closing = abap_true.
          temp133 = join( first = mr_line->note
second = lv_value ).
        ELSE.
          temp133 = mr_line->note.
        ENDIF.
        mr_line->note = temp133.

      WHEN `SpecifiedTradeProduct/GlobalID`.
        IF closing = abap_true.
          CLEAR mr_line->standard_id.
          mr_line->standard_id-id = lv_value.
          mr_line->standard_id-scheme = attr( `schemeID` ).
        ENDIF.
      WHEN `SpecifiedTradeProduct/SellerAssignedID`.
        IF closing = abap_true.
          temp134 = lv_value.
        ELSE.
          temp134 = mr_line->seller_item_id.
        ENDIF.
        mr_line->seller_item_id = temp134.
      WHEN `SpecifiedTradeProduct/BuyerAssignedID`.
        IF closing = abap_true.
          temp135 = lv_value.
        ELSE.
          temp135 = mr_line->buyer_item_id.
        ENDIF.
        mr_line->buyer_item_id = temp135.
      WHEN `SpecifiedTradeProduct/Name`.
        IF closing = abap_true.
          temp136 = lv_value.
        ELSE.
          temp136 = mr_line->name.
        ENDIF.
        mr_line->name = temp136.
      WHEN `SpecifiedTradeProduct/Description`.
        IF closing = abap_true.
          temp137 = lv_value.
        ELSE.
          temp137 = mr_line->description.
        ENDIF.
        mr_line->description = temp137.
      WHEN `SpecifiedTradeProduct/ApplicableProductCharacteristic/Description`.
        IF closing = abap_true.
          temp139 = sy-tabix.
          READ TABLE mr_line->t_attribute INDEX lv_attribute ASSIGNING <temp138>.
          sy-tabix = temp139.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp138>-name = lv_value.
        ENDIF.
      WHEN `SpecifiedTradeProduct/ApplicableProductCharacteristic/Value`.
        IF closing = abap_true.
          temp141 = sy-tabix.
          READ TABLE mr_line->t_attribute INDEX lv_attribute ASSIGNING <temp140>.
          sy-tabix = temp141.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp140>-value = lv_value.
        ENDIF.
      WHEN `SpecifiedTradeProduct/DesignatedProductClassification/ClassCode`.
        IF closing = abap_true.
          temp50 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp49>.
          sy-tabix = temp50.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          CLEAR <temp49>.
          temp52 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp51>.
          sy-tabix = temp52.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp51>-id = lv_value.
          temp54 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp53>.
          sy-tabix = temp54.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp53>-scheme = attr( `listID` ).
          temp56 = sy-tabix.
          READ TABLE mr_line->t_classification INDEX lv_class ASSIGNING <temp55>.
          sy-tabix = temp56.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp55>-version = attr( `listVersionID` ).
        ENDIF.
      WHEN `SpecifiedTradeProduct/OriginTradeCountry/ID`.
        IF closing = abap_true.
          temp142 = lv_value.
        ELSE.
          temp142 = mr_line->origin_country.
        ENDIF.
        mr_line->origin_country = temp142.

      WHEN `SpecifiedLineTradeAgreement/BuyerOrderReferencedDocument/LineID`.
        IF closing = abap_true.
          temp143 = lv_value.
        ELSE.
          temp143 = mr_line->order_line_ref.
        ENDIF.
        mr_line->order_line_ref = temp143.
      WHEN `SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/ChargeAmount`.
        IF closing = abap_true.
          mr_line->gross_price = to_decimal( ).
        ENDIF.
      WHEN `SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/AppliedTradeAllowanceCharge/ActualAmount`.
        IF closing = abap_true.
          mr_line->price_discount = to_decimal( ).
        ENDIF.
      WHEN `SpecifiedLineTradeAgreement/NetPriceProductTradePrice/ChargeAmount`.
        IF closing = abap_true.
          mr_line->net_price = to_decimal( ).
        ENDIF.
      WHEN `SpecifiedLineTradeAgreement/GrossPriceProductTradePrice/BasisQuantity`
        OR `SpecifiedLineTradeAgreement/NetPriceProductTradePrice/BasisQuantity`.
        IF closing = abap_true.
          mr_line->price_base_quantity = to_decimal( ).
          mr_line->price_base_unit     = attr( `unitCode` ).
        ENDIF.

      WHEN `SpecifiedLineTradeDelivery/BilledQuantity`.
        IF closing = abap_true.
          mr_line->quantity = to_decimal( ).
          mr_line->unit     = attr( `unitCode` ).
        ENDIF.

      WHEN `SpecifiedLineTradeSettlement/ApplicableTradeTax/CategoryCode`.
        IF closing = abap_true.
          temp144 = lv_value.
        ELSE.
          temp144 = mr_line->vat_category.
        ENDIF.
        mr_line->vat_category = temp144.
      WHEN `SpecifiedLineTradeSettlement/ApplicableTradeTax/RateApplicablePercent`.
        IF closing = abap_true.
          mr_line->vat_rate = to_decimal( ).
        ENDIF.
      WHEN `SpecifiedLineTradeSettlement/BillingSpecifiedPeriod/StartDateTime/DateTimeString`.
        IF closing = abap_true.
          mr_line->period_start = to_date( ).
        ENDIF.
      WHEN `SpecifiedLineTradeSettlement/BillingSpecifiedPeriod/EndDateTime/DateTimeString`.
        IF closing = abap_true.
          mr_line->period_end = to_date( ).
        ENDIF.

      WHEN `SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/ChargeIndicator/Indicator`.
        IF closing = abap_true.
          mr_line_charge->charge = to_bool( ).
        ENDIF.
      WHEN `SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/CalculationPercent`.
        IF closing = abap_true.
          mr_line_charge->percent = to_decimal( ).
        ENDIF.
      WHEN `SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/BasisAmount`.
        IF closing = abap_true.
          IF mr_line_charge->charge = abap_true.
            temp145 = `BR-DEC-28`.
          ELSE.
            temp145 = `BR-DEC-25`.
          ENDIF.
          IF mr_line_charge->charge = abap_true.
            temp57 = `BT-142`.
          ELSE.
            temp57 = `BT-137`.
          ENDIF.
          mr_line_charge->base_amount = to_amount( rule = temp145
                                                   term = temp57 ).
        ENDIF.
      WHEN `SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/ActualAmount`.
        IF closing = abap_true.
          IF mr_line_charge->charge = abap_true.
            temp146 = `BR-DEC-27`.
          ELSE.
            temp146 = `BR-DEC-24`.
          ENDIF.
          IF mr_line_charge->charge = abap_true.
            temp58 = `BT-141`.
          ELSE.
            temp58 = `BT-136`.
          ENDIF.
          mr_line_charge->amount = to_amount( rule = temp146
                                              term = temp58 ).
        ENDIF.
      WHEN `SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/ReasonCode`.
        IF closing = abap_true.
          temp147 = lv_value.
        ELSE.
          temp147 = mr_line_charge->reason_code.
        ENDIF.
        mr_line_charge->reason_code = temp147.
      WHEN `SpecifiedLineTradeSettlement/SpecifiedTradeAllowanceCharge/Reason`.
        IF closing = abap_true.
          temp148 = lv_value.
        ELSE.
          temp148 = mr_line_charge->reason.
        ENDIF.
        mr_line_charge->reason = temp148.

      WHEN `SpecifiedLineTradeSettlement/SpecifiedTradeSettlementLineMonetarySummation/LineTotalAmount`.
        IF closing = abap_true.
          mr_line->net_amount = to_amount( rule = `BR-DEC-23`
                                           term = `BT-131` ).
        ENDIF.
      WHEN `SpecifiedLineTradeSettlement/AdditionalReferencedDocument`.
        IF closing = abap_true.
          IF mv_doc_type = `130`.
            CLEAR mr_line->object_id.
            mr_line->object_id-id = ms_document-id.
            mr_line->object_id-scheme = mv_doc_scheme.
          ELSE.
            temp149 = |/CrossIndustryInvoice/{ mv_path } { mv_doc_type }|.
            INSERT temp149 INTO TABLE gt_skipped.
          ENDIF.
        ENDIF.
      WHEN `SpecifiedLineTradeSettlement/AdditionalReferencedDocument/IssuerAssignedID`.
        IF closing = abap_true.
          temp150 = lv_value.
        ELSE.
          temp150 = ms_document-id.
        ENDIF.
        ms_document-id = temp150.
      WHEN `SpecifiedLineTradeSettlement/AdditionalReferencedDocument/TypeCode`.
        IF closing = abap_true.
          temp151 = lv_value.
        ELSE.
          temp151 = mv_doc_type.
        ENDIF.
        mv_doc_type = temp151.
      WHEN `SpecifiedLineTradeSettlement/AdditionalReferencedDocument/ReferenceTypeCode`.
        IF closing = abap_true.
          temp152 = lv_value.
        ELSE.
          temp152 = mv_doc_scheme.
        ENDIF.
        mv_doc_scheme = temp152.
      WHEN `SpecifiedLineTradeSettlement/ReceivableSpecifiedTradeAccountingAccount/ID`.
        IF closing = abap_true.
          temp153 = lv_value.
        ELSE.
          temp153 = mr_line->accounting_ref.
        ENDIF.
        mr_line->accounting_ref = temp153.

      WHEN OTHERS.
        result = abap_false.
    ENDCASE.

  ENDMETHOD.

ENDCLASS.
