CLASS ltcl_ubl DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS write_invoice           FOR TESTING.
    METHODS write_credit_note       FOR TESTING.
    METHODS write_note_subject      FOR TESTING.
    METHODS write_creditor_id       FOR TESTING.
    METHODS write_not_subject_rate  FOR TESTING.
    METHODS write_one_means_text    FOR TESTING.
    METHODS write_zugferd_profile   FOR TESTING.
    METHODS write_unknown_type_code FOR TESTING.
    METHODS write_party_details FOR TESTING.
    METHODS tax_point_codes         FOR TESTING.
    METHODS round_trip_invoice      FOR TESTING.
    METHODS round_trip_credit_note  FOR TESTING.
    METHODS read_other_prefixes     FOR TESTING.
    METHODS read_skips_unknown      FOR TESTING.
    METHODS read_values_on_own_lines FOR TESTING.
    METHODS read_blank_value        FOR TESTING.
    METHODS read_date_time_zone     FOR TESTING.
    METHODS read_not_a_date FOR TESTING.
    METHODS read_scheme_case FOR TESTING.
    METHODS read_note_hash          FOR TESTING.
    METHODS read_wrong_root         FOR TESTING.
    METHODS read_not_well_formed    FOR TESTING.

    "! An invoice with every field of the model filled
    CLASS-METHODS full
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! The invoice, written in UBL and read, against what was written
    CLASS-METHODS assert_round_trip
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! An invoice XRechnung accepts: the fields it asks for and one line
    CLASS-METHODS minimal
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! The XML of an invoice as text
    CLASS-METHODS xml
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        profile       TYPE string DEFAULT zabapdoc_cl_adoc_einv=>profiles-xrechnung
      RETURNING
        VALUE(result) TYPE string.

    "! True when write( ) raises
    CLASS-METHODS raises
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        profile       TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.


CLASS ltcl_ubl IMPLEMENTATION.

  METHOD minimal.

    result = VALUE #(
      number          = `RE-2027-0001`
      issue_date      = `20270115`
      type_code       = zabapdoc_cl_adoc_einv=>type_codes-invoice
      currency        = `EUR`
      due_date        = `20270214`
      buyer_reference = `04011000-12345-34`
      seller          = VALUE #(
        name               = `ACME GmbH`
        vat_id             = `DE123456789`
        electronic_address = VALUE #( id = `invoice@acme.example` scheme = `EM` )
        address            = VALUE #( line1 = `Example Street 1` city = `Berlin` post_code = `10115` country = `DE` )
        contact            = VALUE #( name = `Accounts receivable` phone = `+49 30 1234567`
                                      email = `ar@acme.example` ) )
      buyer           = VALUE #(
        name               = `Example AG`
        electronic_address = VALUE #( id = `invoices@example.example` scheme = `EM` )
        address            = VALUE #( line1 = `Sample Road 2` city = `Hamburg` post_code = `20095` country = `DE` ) )
      delivery        = VALUE #( date = `20270110` )
      payment         = VALUE #( means_code = `58`
                                 t_account  = VALUE #( ( id = `DE91100000000123456789` ) )
                                 terms      = `Payable within 30 days net` )
      totals          = VALUE #( line_total = `1200.00` net_total = `1200.00` vat_total = `228.00`
                                 gross_total = `1428.00` due = `1428.00` )
      t_vat           = VALUE #( ( taxable_amount = `1200.00` tax_amount = `228.00` category = `S` rate = 19 ) )
      t_line          = VALUE #( ( id = `1` name = `Pump` quantity = 12 unit = `C62` net_price = `100.00`
                                   net_amount = `1200.00` vat_category = `S` vat_rate = 19 ) ) ).

  ENDMETHOD.

  METHOD xml.

    result = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                 zabapdoc_cl_adoc_einv_ubl=>write( invoice = invoice
                                                    profile = profile ) ).

  ENDMETHOD.

  METHOD raises.

    TRY.
        zabapdoc_cl_adoc_einv_ubl=>write( invoice = invoice
                                           profile = profile ).
      CATCH zabapdoc_cx_adoc_einv_error.
        result = abap_true.
    ENDTRY.

  ENDMETHOD.

  METHOD write_invoice.

    DATA(lv_xml) = xml( minimal( ) ).

    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<Invoice xmlns="urn:oasis:names:specification:ubl:schema:xsd:Invoice-2"*`
        act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<cbc:CustomizationID>urn:cen.eu:en16931:2017##compliant##urn:xeinkauf.de:kosit:xrechnung_3.0<*`
        act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:IssueDate>2027-01-15</cbc:IssueDate>*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:DueDate>2027-02-14</cbc:DueDate>*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:InvoicedQuantity unitCode="C62">12</cbc:InvoicedQuantity>*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:PayableAmount currencyID="EUR">1428.00</cbc:PayableAmount>*`
                                         act = lv_xml ).

  ENDMETHOD.

  METHOD write_credit_note.

    DATA(ls_invoice) = minimal( ).
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    ls_invoice-project_ref = `PRJ-7`.

    DATA(lv_xml) = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<CreditNote xmlns="urn:oasis:names:specification:ubl:schema:xsd:CreditNote-2"*`
        act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:CreditNoteTypeCode>381</cbc:CreditNoteTypeCode>*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cac:CreditNoteLine>*<cbc:CreditedQuantity unitCode="C62">12<*`
                                         act = lv_xml ).
    " a credit note carries the due date in the payment means, the project as a document of type 50
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:PaymentDueDate>2027-02-14</cbc:PaymentDueDate>*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:ID>PRJ-7</cbc:ID>*<cbc:DocumentTypeCode>50<*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_false( xsdbool( lv_xml CS `<cbc:DueDate>` ) ).

  ENDMETHOD.

  METHOD write_note_subject.

    DATA(ls_invoice) = minimal( ).
    ls_invoice-t_note = VALUE #( ( subject_code = `AAI` text = `Thank you` ) ( text = `Plain` ) ).

    DATA(lv_xml) = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:Note>##AAI##Thank you</cbc:Note>*<cbc:Note>Plain</cbc:Note>*`
                                         act = lv_xml ).

  ENDMETHOD.

  METHOD write_creditor_id.

    DATA(ls_invoice) = minimal( ).
    ls_invoice-payment-mandate-creditor_id = `DE98ZZZ09999999999`.

    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<cac:AccountingSupplierParty>*<cbc:ID schemeID="SEPA">DE98ZZZ09999999999<*<cac:AccountingCustomerParty>*`
        act = xml( ls_invoice ) ).

    " with a payee it is the payee's
    ls_invoice-payee-name = `Example Factoring GmbH`.
    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<cac:PayeeParty>*<cbc:ID schemeID="SEPA">DE98ZZZ09999999999<*</cac:PayeeParty>*`
        act = xml( ls_invoice ) ).

  ENDMETHOD.

  METHOD write_not_subject_rate.

    " BR-DE-14: the VAT category rate (BT-119) of a VAT breakdown must be there, also for
    " the category O (not subject to VAT) - the XRechnung test suite writes 0
    " (01.04a-INVOICE_ubl.xml). BR-O-05: the line (BT-152) has no rate
    DATA(ls_invoice) = minimal( ).
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-t_vat.
    ls_invoice-seller-tax_id = `123/456/789`.
    ls_invoice-t_line[ 1 ]-vat_category = `O`.
    ls_invoice-t_line[ 1 ]-vat_rate = 0.
    ls_invoice-t_vat = VALUE #( ( taxable_amount = `1200.00` category = `O` exemption_reason = `Not subject to VAT` ) ).
    ls_invoice-totals = VALUE #( line_total = `1200.00` net_total = `1200.00` gross_total = `1200.00` due = `1200.00` ).

    DATA(lv_xml) = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_xml sub = `<cbc:Percent>0</cbc:Percent>` ) ).
    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<cac:TaxCategory>*<cbc:ID>O</cbc:ID>*<cbc:Percent>0</cbc:Percent>*</cac:TaxCategory>*`
        act = lv_xml ).

  ENDMETHOD.

  METHOD write_one_means_text.

    " UBL-SR-46: payment means text shall occur maximum once - an invoice with two credit
    " transfers has two payment means, and the text (BT-82) stands at the first one
    DATA(ls_invoice) = minimal( ).
    ls_invoice-payment-means_text = `SEPA credit transfer`.
    ls_invoice-payment-t_account = VALUE #( ( id = `DE91100000000123456789` ) ( id = `DE75512108001245126199` ) ).

    DATA(lv_xml) = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = lv_xml sub = `<cac:PaymentMeans>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_xml sub = ` name="SEPA credit transfer"` ) ).
    " read again: the text and both accounts
    DATA(ls_read) = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-payment
                                        act = ls_read-payment ).

  ENDMETHOD.

  METHOD write_zugferd_profile.

    cl_abap_unit_assert=>assert_true( raises( invoice = minimal( )
                                              profile = `BASIC` ) ).
    cl_abap_unit_assert=>assert_true( raises( invoice = minimal( )
                                              profile = `EXTENDED` ) ).
    cl_abap_unit_assert=>assert_false( raises( invoice = minimal( )
                                               profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD write_unknown_type_code.

    DATA(ls_invoice) = minimal( ).
    ls_invoice-type_code = `326`.

    cl_abap_unit_assert=>assert_true( raises( invoice = ls_invoice
                                              profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD write_party_details.

    " an identifier row without an identifier would be an empty element, which UBL does not
    " allow; the additional legal information (BT-33) is the seller's only
    DATA(ls_invoice) = minimal( ).
    ls_invoice-buyer-t_id = VALUE #( ( scheme = `0088` ) ).
    ls_invoice-seller-legal_info = `Registered in Berlin`.
    ls_invoice-buyer-legal_info = `not in the role`.

    DATA(lv_xml) = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_false( xsdbool( lv_xml CS `PartyIdentification` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_xml sub = `<cbc:CompanyLegalForm>` ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( lv_xml CS `not in the role` ) ).

  ENDMETHOD.

  METHOD tax_point_codes.

    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = zabapdoc_cl_adoc_einv_ubl=>tax_point_code_ubl( `5` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `35`
                                        act = zabapdoc_cl_adoc_einv_ubl=>tax_point_code_ubl( `29` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `432`
                                        act = zabapdoc_cl_adoc_einv_ubl=>tax_point_code_ubl( `72` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `72`
                                        act = zabapdoc_cl_adoc_einv_ubl=>tax_point_code_cii( `432` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `X`
                                        act = zabapdoc_cl_adoc_einv_ubl=>tax_point_code_cii( `X` ) ).

  ENDMETHOD.

  METHOD full.


    result = VALUE #(
      number               = `RE-2027-0001`
      issue_date           = `20270115`
      type_code            = `380`
      currency             = `EUR`
      tax_currency         = `EUR`
      tax_point_date       = `20270115`
      tax_point_code       = `5`
      due_date             = `20270214`
      buyer_reference      = `04011000-12345-34`
      project_ref          = `PRJ-7`
      contract_ref         = `CON-2026-17`
      order_ref            = `PO-4711`
      sales_order_ref      = `SO-0815`
      receiving_advice_ref = `RA-1`
      despatch_advice_ref  = `DA-1`
      tender_ref           = `LOT-3`
      object_id            = VALUE #( id = `OBJ-9` scheme = `AAA` )
      accounting_ref       = `4711-0001`
      t_note               = VALUE #( ( subject_code = `AAI` text = `Thank you for your order.` )
                                      ( subject_code = `REG` text = `ACME GmbH, Example Street 1` ) )
      business_process     = `urn:fdc:example.com:process:01`
      t_preceding          = VALUE #( ( number = `RE-2026-0099` issue_date = `20261201` ) )
      seller               = VALUE #(
        name               = `ACME GmbH`
        trading_name       = `ACME`
        t_id               = VALUE #( ( id = `4000001123452` scheme = `0088` ) )
        legal_id           = VALUE #( id = `HRB 12345` )
        vat_id             = `DE123456789`
        tax_id             = `201/113/40209`
        legal_info         = `Managing director: Example Person`
        electronic_address = VALUE #( id = `invoice@acme.example` scheme = `EM` )
        address            = VALUE #( line1 = `Example Street 1` line2 = `Building B` line3 = `Floor 3`
                                      city = `Berlin` post_code = `10115` subdivision = `BE` country = `DE` )
        contact            = VALUE #( name = `Accounts receivable` phone = `+49 30 1234567`
                                      email = `ar@acme.example` ) )
      buyer                = VALUE #(
        name               = `Example AG`
        trading_name       = `Example`
        t_id               = VALUE #( ( id = `B-100` ) )
        legal_id           = VALUE #( id = `HRB 54321` scheme = `0002` )
        vat_id             = `DE987654321`
        electronic_address = VALUE #( id = `invoices@example.example` scheme = `EM` )
        address            = VALUE #( line1 = `Sample Road 2` city = `Hamburg` post_code = `20095` country = `DE` )
        contact            = VALUE #( name = `Purchasing` phone = `+49 40 7654321` email = `buy@example.example` ) )
      payee                = VALUE #(
        name               = `Example Factoring GmbH`
        t_id               = VALUE #( ( id = `P-1` ) )
        legal_id           = VALUE #( id = `HRB 999` ) )
      tax_representative   = VALUE #(
        name               = `Example Tax Representative`
        vat_id             = `DE111111111`
        address            = VALUE #( line1 = `Tax Lane 3` city = `Munich` post_code = `80331` country = `DE` ) )
      delivery             = VALUE #(
        party_name         = `Example AG, warehouse`
        location_id        = VALUE #( id = `4000001987658` scheme = `0088` )
        date               = `20270110`
        address            = VALUE #( line1 = `Dock 4` city = `Hamburg` post_code = `20097` country = `DE` ) )
      period_start         = `20270101`
      period_end           = `20270131`
      payment              = VALUE #(
        means_code         = `58`
        means_text         = `SEPA credit transfer`
        remittance         = `RE-2027-0001`
        t_account          = VALUE #( ( id = `DE02120300000000202051` name = `ACME GmbH` provider_id = `BYLADEM1001` ) )
        card               = VALUE #( number = `1234` holder = `Example Person` )
        mandate            = VALUE #( id = `MANDATE-1` creditor_id = `DE98ZZZ09999999999`
                                      debited_account = `DE02500105170137075030` )
        terms              = `30 days net` )
      t_allowance_charge   = VALUE #( ( charge = abap_false amount = `10.00` base_amount = `1200.00` percent = 1
                                        vat_category = `S` vat_rate = 19 reason = `Discount` reason_code = `95` )
                                      ( charge = abap_true amount = `20.00` vat_category = `S` vat_rate = 19
                                        reason = `Freight` reason_code = `FC` ) )
      totals               = VALUE #( line_total = `1200.00` allowance_total = `10.00` charge_total = `20.00`
                                      net_total = `1210.00` vat_total = `229.90` vat_total_tax_currency = `229.90`
                                      gross_total = `1439.90` paid = `0.00` rounding = `0.00` due = `1439.90` )
      t_vat                = VALUE #( ( taxable_amount = `1210.00` tax_amount = `229.90` category = `S` rate = 19 ) )
      t_attachment         = VALUE #( ( id = `TS-1` description = `Timesheet` uri = `https://acme.example/ts/1`
                                        content = `25504446` mime_code = `application/pdf` filename = `ts.pdf` ) )
      t_line               = VALUE #( (
        id                  = `1`
        note                = `Spare part`
        object_id           = VALUE #( id = `OBJ-L1` scheme = `AAA` )
        quantity            = 12
        unit                = `C62`
        net_amount          = `1200.00`
        order_line_ref      = `10`
        accounting_ref      = `4711-0002`
        period_start        = `20270101`
        period_end          = `20270131`
        t_allowance_charge  = VALUE #( ( charge = abap_false amount = `0.00` base_amount = `1200.00` percent = 0
                                         reason = `None` reason_code = `95` ) )
        net_price           = `100.00`
        price_discount      = `5.00`
        gross_price         = `105.00`
        price_base_quantity = 1
        price_base_unit     = `C62`
        vat_category        = `S`
        vat_rate            = 19
        name                = `Pump`
        description         = `Centrifugal pump`
        seller_item_id      = `P-100`
        buyer_item_id       = `B-200`
        standard_id         = VALUE #( id = `4012345000009` scheme = `0160` )
        t_classification    = VALUE #( ( id = `42121500` scheme = `MP` version = `25` ) )
        origin_country      = `DE`
        t_attribute         = VALUE #( ( name = `Colour` value = `Blue` ) ) ) ) ).


  ENDMETHOD.

  METHOD assert_round_trip.

    DATA(ls_read) = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_ubl=>write(
                                                          invoice = invoice
                                                          profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

    " what the writer adds or leaves out: BT-24 of the profile; BT-111 is written only
    " when the VAT accounting currency differs from the invoice currency
    DATA(ls_expected) = invoice.
    ls_expected-specification_id = zabapdoc_cl_adoc_einv_cii=>guideline-en16931.
    CLEAR ls_expected-totals-vat_total_tax_currency.
    cl_abap_unit_assert=>assert_equals( exp = ls_expected
                                        act = ls_read ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_ubl=>skipped( ) ).

  ENDMETHOD.

  METHOD round_trip_invoice.

    assert_round_trip( full( ) ).
    assert_round_trip( minimal( ) ).

  ENDMETHOD.

  METHOD round_trip_credit_note.

    DATA(ls_invoice) = full( ).
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    ls_invoice-t_preceding = VALUE #( ( number = `RE-2026-0099` issue_date = `20261201` )
                                      ( number = `RE-2026-0100` issue_date = `20261202` ) ).

    assert_round_trip( ls_invoice ).

  ENDMETHOD.

  METHOD read_other_prefixes.

    DATA(lv_xml) = xml( minimal( ) ).
    DATA(lv_other) = lv_xml.
    lv_other = replace( val = lv_other sub = `xmlns:cac=` with = `xmlns:a=` occ = 0 ).
    lv_other = replace( val = lv_other sub = `cac:` with = `a:` occ = 0 ).
    lv_other = replace( val = lv_other sub = `xmlns:cbc=` with = `xmlns:b=` occ = 0 ).
    lv_other = replace( val = lv_other sub = `cbc:` with = `b:` occ = 0 ).
    lv_other = replace( val = lv_other sub = `<Invoice xmlns=` with = `<inv:Invoice xmlns:inv=` occ = 0 ).
    lv_other = replace( val = lv_other sub = `</Invoice>` with = `</inv:Invoice>` occ = 0 ).

    cl_abap_unit_assert=>assert_equals(
        exp = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) )
        act = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_other ) ) ).

  ENDMETHOD.

  METHOD read_skips_unknown.

    DATA(lv_xml) = replace( val  = xml( minimal( ) )
                            sub  = `<cbc:BuyerReference>`
                            with = `<cbc:LineCountNumeric>1</cbc:LineCountNumeric><cbc:BuyerReference>` ).

    DATA(ls_invoice) = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `/Invoice/LineCountNumeric` ) )
                                        act = zabapdoc_cl_adoc_einv_ubl=>skipped( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `04011000-12345-34`
                                        act = ls_invoice-buyer_reference ).

  ENDMETHOD.

  METHOD read_values_on_own_lines.

    " every code, identifier, number, date and indicator on a line of its own, indented,
    " as some serializers write it. XML Schema collapses the white space around them, and
    " the rules of EN 16931 compare with normalize-space( ): it is the same invoice
    DATA(lv_xml) = xml( full( ) ).
    DATA(lv_wrapped) = replace( val   = lv_xml
                                regex = `(<[a-z]+:[A-Za-z]*(Code|ID|Amount|Quantity|Percent|Numeric|Date|DateTimeString|Indicator)( [^>]*)?>)([^<>]+)</`
                                with  = |$1\n      $4\n    </|
                                occ   = 0 ).
    cl_abap_unit_assert=>assert_differs( exp = lv_xml
                                         act = lv_wrapped ).

    DATA(ls_expected) = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).
    DATA(ls_invoice) = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_wrapped ) ).

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_ubl=>skipped( ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_expected-issue_date
                                        act = ls_invoice-issue_date ).
    cl_abap_unit_assert=>assert_equals( exp = ls_expected-totals
                                        act = ls_invoice-totals ).
    cl_abap_unit_assert=>assert_equals( exp = ls_expected
                                        act = ls_invoice ).

  ENDMETHOD.

  METHOD read_blank_value.

    " BR-06 of EN 16931 tests normalize-space( ) of the seller name (BT-27): a name of
    " white space only is no name
    DATA(lv_xml) = xml( minimal( ) ).
    DATA(lv_blank) = replace( val  = lv_xml
                              sub  = `<cbc:RegistrationName>ACME GmbH</cbc:RegistrationName>`
                              with = |<cbc:RegistrationName> \n </cbc:RegistrationName>| ).
    cl_abap_unit_assert=>assert_differs( exp = lv_xml
                                         act = lv_blank ).

    DATA(ls_invoice) = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_blank ) ).

    cl_abap_unit_assert=>assert_initial( ls_invoice-seller-name ).
    cl_abap_unit_assert=>assert_equals( exp = `Example AG`
                                        act = ls_invoice-buyer-name ).

    " a text keeps its white space: BR-DE-18 asks for the line feed behind a discount line
    DATA(lv_terms) = replace( val  = lv_xml
                              sub  = `<cbc:Note>Payable within 30 days net</cbc:Note>`
                              with = |<cbc:Note>#SKONTO#TAGE=14#PROZENT=2.00#\n</cbc:Note>| ).
    cl_abap_unit_assert=>assert_differs( exp = lv_xml
                                         act = lv_terms ).
    ls_invoice = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_terms ) ).
    cl_abap_unit_assert=>assert_equals( exp = |#SKONTO#TAGE=14#PROZENT=2.00#\n|
                                        act = ls_invoice-payment-terms ).

  ENDMETHOD.

  METHOD read_date_time_zone.

    " xs:date, the type of every date of UBL 2.1, may end with a time zone (Z, +hh:mm,
    " -hh:mm): the date is the one before it. BR-03 - an invoice shall have an issue date
    " (BT-2) - is not broken by such a date
    DATA(lv_xml) = xml( minimal( ) ).
    DATA(lt_zone) = VALUE string_table( ( `Z` ) ( `+01:00` ) ( `-05:00` ) ).
    LOOP AT lt_zone INTO DATA(lv_zone).
      DATA(lv_zoned) = replace( val  = lv_xml
                                sub  = `<cbc:IssueDate>2027-01-15</cbc:IssueDate>`
                                with = |<cbc:IssueDate>2027-01-15{ lv_zone }</cbc:IssueDate>| ).
      cl_abap_unit_assert=>assert_differs( exp = lv_xml
                                           act = lv_zoned ).

      DATA(ls_invoice) = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_zoned ) ).

      cl_abap_unit_assert=>assert_equals( exp = `20270115`
                                          act = ls_invoice-issue_date
                                          msg = lv_zone ).
      cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_ubl=>skipped( )
                                           msg = lv_zone ).
      cl_abap_unit_assert=>assert_initial(
          act = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_zoned ) )
          msg = lv_zone ).
    ENDLOOP.

    " what is no time zone is no date
    lv_zoned = replace( val  = lv_xml
                        sub  = `<cbc:IssueDate>2027-01-15</cbc:IssueDate>`
                        with = `<cbc:IssueDate>2027-01-15T10:00</cbc:IssueDate>` ).
    ls_invoice = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_zoned ) ).
    cl_abap_unit_assert=>assert_initial( ls_invoice-issue_date ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `/Invoice/IssueDate 2027-01-15T10:00` ) )
                                        act = zabapdoc_cl_adoc_einv_ubl=>skipped( ) ).

  ENDMETHOD.

  METHOD read_not_a_date.

    " a date that is no day of the calendar is no date
    DATA(lv_xml) = xml( minimal( ) ).
    DATA(lt_text) = VALUE string_table( ( `2027-02-29` ) ( `2027-04-31` ) ( `2027-13-01` ) ( `2027-00-10` ) ( `2-27-01-15` ) ).
    LOOP AT lt_text INTO DATA(lv_text).
      DATA(ls_invoice) = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string(
          replace( val  = lv_xml
                   sub  = `<cbc:IssueDate>2027-01-15<`
                   with = |<cbc:IssueDate>{ lv_text }<| ) ) ).
      cl_abap_unit_assert=>assert_initial( act = ls_invoice-issue_date
                                           msg = lv_text ).
      cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( |/Invoice/IssueDate { lv_text }| ) )
                                          act = zabapdoc_cl_adoc_einv_ubl=>skipped( ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD read_scheme_case.

    " the reference validators compare the tax scheme VAT and the scheme SEPA of the
    " creditor identifier (BT-90) in upper case: `vat` and `sepa` are the same
    DATA(ls_invoice) = minimal( ).
    ls_invoice-payment-mandate = VALUE #( id = `M-1` creditor_id = `DE98ZZZ09999999999` ).
    DATA(lv_xml) = replace( val  = xml( ls_invoice )
                            sub  = `<cbc:ID>VAT</cbc:ID>`
                            with = `<cbc:ID>vat</cbc:ID>`
                            occ  = 0 ).
    lv_xml = replace( val  = lv_xml
                      sub  = `schemeID="SEPA"`
                      with = `schemeID="sepa"` ).

    DATA(ls_read) = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-seller
                                        act = ls_read-seller ).
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-payment-mandate
                                        act = ls_read-payment-mandate ).

  ENDMETHOD.

  METHOD read_note_hash.

    " UBL has no element for the subject code of a note (BT-21): it stands as #code#
    " before the text, a code of UNTDID 4451 (BR-CL-08). A note that only starts with a
    " word between two hashes has no subject code - the text is the whole note
    DATA(lv_xml) = replace( val  = xml( minimal( ) )
                            sub  = `<cbc:DocumentCurrencyCode>`
                            with = `<cbc:Note>#AAI#General information</cbc:Note>` &&
                                   `<cbc:Note>#1 of 2# partial delivery</cbc:Note><cbc:DocumentCurrencyCode>` ).

    DATA(ls_invoice) = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabapdoc_cl_adoc_einv=>ty_t_note( ( subject_code = `AAI` text = `General information` )
                                                      ( text = `#1 of 2# partial delivery` ) )
        act = ls_invoice-t_note ).
    " and no rule is broken: the reference validators accept the file
    cl_abap_unit_assert=>assert_initial(
        zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ) ).
    " written again, the note is the same
    cl_abap_unit_assert=>assert_true( xsdbool( xml( ls_invoice ) CS `<cbc:Note>#1 of 2# partial delivery</cbc:Note>` ) ).

  ENDMETHOD.

  METHOD read_wrong_root.

    TRY.
        zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string(
                                              `<Order><ID>1</ID></Order>` ) ).
        cl_abap_unit_assert=>fail( `a root other than Invoice or CreditNote raises` ).
      CATCH zabapdoc_cx_adoc_einv_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD read_not_well_formed.

    TRY.
        zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string(
                                              `<Invoice><ID>1</ID>` ) ).
        cl_abap_unit_assert=>fail( `XML that is not well-formed raises` ).
      CATCH zabapdoc_cx_adoc_einv_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
