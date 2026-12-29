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
    DATA temp5 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp1 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp4 LIKE LINE OF temp3.

    CLEAR result.
    result-number = `RE-2027-0001`.
    result-issue_date = `20270115`.
    result-type_code = zabapdoc_cl_adoc_einv=>type_codes-invoice.
    result-currency = `EUR`.
    result-due_date = `20270214`.
    result-buyer_reference = `04011000-12345-34`.
    CLEAR result-seller.
    result-seller-name = `ACME GmbH`.
    result-seller-vat_id = `DE123456789`.
    CLEAR result-seller-electronic_address.
    result-seller-electronic_address-id = `invoice@acme.example`.
    result-seller-electronic_address-scheme = `EM`.
    CLEAR result-seller-address.
    result-seller-address-line1 = `Example Street 1`.
    result-seller-address-city = `Berlin`.
    result-seller-address-post_code = `10115`.
    result-seller-address-country = `DE`.
    CLEAR result-seller-contact.
    result-seller-contact-name = `Accounts receivable`.
    result-seller-contact-phone = `+49 30 1234567`.
    result-seller-contact-email = `ar@acme.example`.
    CLEAR result-buyer.
    result-buyer-name = `Example AG`.
    CLEAR result-buyer-electronic_address.
    result-buyer-electronic_address-id = `invoices@example.example`.
    result-buyer-electronic_address-scheme = `EM`.
    CLEAR result-buyer-address.
    result-buyer-address-line1 = `Sample Road 2`.
    result-buyer-address-city = `Hamburg`.
    result-buyer-address-post_code = `20095`.
    result-buyer-address-country = `DE`.
    CLEAR result-delivery.
    result-delivery-date = `20270110`.
    CLEAR result-payment.
    result-payment-means_code = `58`.
    CLEAR temp5.
    temp6-id = `DE91100000000123456789`.
    INSERT temp6 INTO TABLE temp5.
    result-payment-t_account = temp5.
    result-payment-terms = `Payable within 30 days net`.
    CLEAR result-totals.
    result-totals-line_total = `1200.00`.
    result-totals-net_total = `1200.00`.
    result-totals-vat_total = `228.00`.
    result-totals-gross_total = `1428.00`.
    result-totals-due = `1428.00`.
    CLEAR temp1.
    temp2-taxable_amount = `1200.00`.
    temp2-tax_amount = `228.00`.
    temp2-category = `S`.
    temp2-rate = 19.
    INSERT temp2 INTO TABLE temp1.
    result-t_vat = temp1.
    CLEAR temp3.
    temp4-id = `1`.
    temp4-name = `Pump`.
    temp4-quantity = 12.
    temp4-unit = `C62`.
    temp4-net_price = `100.00`.
    temp4-net_amount = `1200.00`.
    temp4-vat_category = `S`.
    temp4-vat_rate = 19.
    INSERT temp4 INTO TABLE temp3.
    result-t_line = temp3.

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

    DATA lv_xml TYPE string.
    lv_xml = xml( minimal( ) ).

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

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lv_xml TYPE string.
    DATA temp1 TYPE xsdboolean.
    ls_invoice = minimal( ).
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    ls_invoice-project_ref = `PRJ-7`.

    lv_xml = xml( ls_invoice ).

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
    temp1 = boolc( lv_xml CS `<cbc:DueDate>` ).
    cl_abap_unit_assert=>assert_false( temp1 ).

  ENDMETHOD.

  METHOD write_note_subject.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp1 TYPE zabapdoc_cl_adoc_einv=>ty_t_note.
    DATA temp2 LIKE LINE OF temp1.
    DATA lv_xml TYPE string.
    ls_invoice = minimal( ).
    CLEAR temp1.
    CLEAR temp2.
    temp2-subject_code = `AAI`.
    temp2-text = `Thank you`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-text = `Plain`.
    INSERT temp2 INTO TABLE temp1.
    ls_invoice-t_note = temp1.

    lv_xml = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:Note>##AAI##Thank you</cbc:Note>*<cbc:Note>Plain</cbc:Note>*`
                                         act = lv_xml ).

  ENDMETHOD.

  METHOD write_creditor_id.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = minimal( ).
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
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp3> LIKE LINE OF ls_invoice-t_line.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF ls_invoice-t_line.
    DATA temp6 LIKE sy-tabix.
    DATA temp7 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp8 LIKE LINE OF temp7.
    DATA lv_xml TYPE string.
    ls_invoice = minimal( ).
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-t_vat.
    ls_invoice-seller-tax_id = `123/456/789`.
    temp4 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp3>-vat_category = `O`.
    temp6 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp5>-vat_rate = 0.
    CLEAR temp7.
    temp8-taxable_amount = `1200.00`.
    temp8-category = `O`.
    temp8-exemption_reason = `Not subject to VAT`.
    INSERT temp8 INTO TABLE temp7.
    ls_invoice-t_vat = temp7.
    CLEAR ls_invoice-totals.
    ls_invoice-totals-line_total = `1200.00`.
    ls_invoice-totals-net_total = `1200.00`.
    ls_invoice-totals-gross_total = `1200.00`.
    ls_invoice-totals-due = `1200.00`.

    lv_xml = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_xml sub = `<cbc:Percent>0</cbc:Percent>` ) ).
    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<cac:TaxCategory>*<cbc:ID>O</cbc:ID>*<cbc:Percent>0</cbc:Percent>*</cac:TaxCategory>*`
        act = lv_xml ).

  ENDMETHOD.

  METHOD write_one_means_text.

    " UBL-SR-46: payment means text shall occur maximum once - an invoice with two credit
    " transfers has two payment means, and the text (BT-82) stands at the first one
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp9 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp10 LIKE LINE OF temp9.
    DATA lv_xml TYPE string.
    DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = minimal( ).
    ls_invoice-payment-means_text = `SEPA credit transfer`.
    CLEAR temp9.
    temp10-id = `DE91100000000123456789`.
    INSERT temp10 INTO TABLE temp9.
    temp10-id = `DE75512108001245126199`.
    INSERT temp10 INTO TABLE temp9.
    ls_invoice-payment-t_account = temp9.

    lv_xml = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = lv_xml sub = `<cac:PaymentMeans>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_xml sub = ` name="SEPA credit transfer"` ) ).
    " read again: the text and both accounts
    ls_read = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).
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

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = minimal( ).
    ls_invoice-type_code = `326`.

    cl_abap_unit_assert=>assert_true( raises( invoice = ls_invoice
                                              profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD write_party_details.

    " an identifier row without an identifier would be an empty element, which UBL does not
    " allow; the additional legal information (BT-33) is the seller's only
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp11 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp12 LIKE LINE OF temp11.
    DATA lv_xml TYPE string.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    ls_invoice = minimal( ).
    CLEAR temp11.
    temp12-scheme = `0088`.
    INSERT temp12 INTO TABLE temp11.
    ls_invoice-buyer-t_id = temp11.
    ls_invoice-seller-legal_info = `Registered in Berlin`.
    ls_invoice-buyer-legal_info = `not in the role`.

    lv_xml = xml( ls_invoice ).

    temp2 = boolc( lv_xml CS `PartyIdentification` ).
    cl_abap_unit_assert=>assert_false( temp2 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_xml sub = `<cbc:CompanyLegalForm>` ) ).
    temp3 = boolc( lv_xml CS `not in the role` ).
    cl_abap_unit_assert=>assert_false( temp3 ).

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
    DATA temp5 TYPE zabapdoc_cl_adoc_einv=>ty_t_note.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE zabapdoc_cl_adoc_einv=>ty_t_preceding.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp17 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp18 LIKE LINE OF temp17.
    DATA temp19 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp20 LIKE LINE OF temp19.
    DATA temp21 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp22 LIKE LINE OF temp21.
    DATA temp23 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp24 LIKE LINE OF temp23.
    DATA temp9 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp11 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp12 LIKE LINE OF temp11.
    DATA temp13 TYPE zabapdoc_cl_adoc_einv=>ty_t_attachment.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp15 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp16 LIKE LINE OF temp15.
    DATA temp25 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp26 LIKE LINE OF temp25.
    DATA temp27 TYPE zabapdoc_cl_adoc_einv=>ty_t_classification.
    DATA temp28 LIKE LINE OF temp27.
    DATA temp29 TYPE zabapdoc_cl_adoc_einv=>ty_t_attribute.
    DATA temp30 LIKE LINE OF temp29.


    CLEAR result.
    result-number = `RE-2027-0001`.
    result-issue_date = `20270115`.
    result-type_code = `380`.
    result-currency = `EUR`.
    result-tax_currency = `EUR`.
    result-tax_point_date = `20270115`.
    result-tax_point_code = `5`.
    result-due_date = `20270214`.
    result-buyer_reference = `04011000-12345-34`.
    result-project_ref = `PRJ-7`.
    result-contract_ref = `CON-2026-17`.
    result-order_ref = `PO-4711`.
    result-sales_order_ref = `SO-0815`.
    result-receiving_advice_ref = `RA-1`.
    result-despatch_advice_ref = `DA-1`.
    result-tender_ref = `LOT-3`.
    CLEAR result-object_id.
    result-object_id-id = `OBJ-9`.
    result-object_id-scheme = `AAA`.
    result-accounting_ref = `4711-0001`.
    CLEAR temp5.
    temp6-subject_code = `AAI`.
    temp6-text = `Thank you for your order.`.
    INSERT temp6 INTO TABLE temp5.
    temp6-subject_code = `REG`.
    temp6-text = `ACME GmbH, Example Street 1`.
    INSERT temp6 INTO TABLE temp5.
    result-t_note = temp5.
    result-business_process = `urn:fdc:example.com:process:01`.
    CLEAR temp7.
    temp8-number = `RE-2026-0099`.
    temp8-issue_date = `20261201`.
    INSERT temp8 INTO TABLE temp7.
    result-t_preceding = temp7.
    CLEAR result-seller.
    result-seller-name = `ACME GmbH`.
    result-seller-trading_name = `ACME`.
    CLEAR temp17.
    temp18-id = `4000001123452`.
    temp18-scheme = `0088`.
    INSERT temp18 INTO TABLE temp17.
    result-seller-t_id = temp17.
    CLEAR result-seller-legal_id.
    result-seller-legal_id-id = `HRB 12345`.
    result-seller-vat_id = `DE123456789`.
    result-seller-tax_id = `201/113/40209`.
    result-seller-legal_info = `Managing director: Example Person`.
    CLEAR result-seller-electronic_address.
    result-seller-electronic_address-id = `invoice@acme.example`.
    result-seller-electronic_address-scheme = `EM`.
    CLEAR result-seller-address.
    result-seller-address-line1 = `Example Street 1`.
    result-seller-address-line2 = `Building B`.
    result-seller-address-line3 = `Floor 3`.
    result-seller-address-city = `Berlin`.
    result-seller-address-post_code = `10115`.
    result-seller-address-subdivision = `BE`.
    result-seller-address-country = `DE`.
    CLEAR result-seller-contact.
    result-seller-contact-name = `Accounts receivable`.
    result-seller-contact-phone = `+49 30 1234567`.
    result-seller-contact-email = `ar@acme.example`.
    CLEAR result-buyer.
    result-buyer-name = `Example AG`.
    result-buyer-trading_name = `Example`.
    CLEAR temp19.
    temp20-id = `B-100`.
    INSERT temp20 INTO TABLE temp19.
    result-buyer-t_id = temp19.
    CLEAR result-buyer-legal_id.
    result-buyer-legal_id-id = `HRB 54321`.
    result-buyer-legal_id-scheme = `0002`.
    result-buyer-vat_id = `DE987654321`.
    CLEAR result-buyer-electronic_address.
    result-buyer-electronic_address-id = `invoices@example.example`.
    result-buyer-electronic_address-scheme = `EM`.
    CLEAR result-buyer-address.
    result-buyer-address-line1 = `Sample Road 2`.
    result-buyer-address-city = `Hamburg`.
    result-buyer-address-post_code = `20095`.
    result-buyer-address-country = `DE`.
    CLEAR result-buyer-contact.
    result-buyer-contact-name = `Purchasing`.
    result-buyer-contact-phone = `+49 40 7654321`.
    result-buyer-contact-email = `buy@example.example`.
    CLEAR result-payee.
    result-payee-name = `Example Factoring GmbH`.
    CLEAR temp21.
    temp22-id = `P-1`.
    INSERT temp22 INTO TABLE temp21.
    result-payee-t_id = temp21.
    CLEAR result-payee-legal_id.
    result-payee-legal_id-id = `HRB 999`.
    CLEAR result-tax_representative.
    result-tax_representative-name = `Example Tax Representative`.
    result-tax_representative-vat_id = `DE111111111`.
    CLEAR result-tax_representative-address.
    result-tax_representative-address-line1 = `Tax Lane 3`.
    result-tax_representative-address-city = `Munich`.
    result-tax_representative-address-post_code = `80331`.
    result-tax_representative-address-country = `DE`.
    CLEAR result-delivery.
    result-delivery-party_name = `Example AG, warehouse`.
    CLEAR result-delivery-location_id.
    result-delivery-location_id-id = `4000001987658`.
    result-delivery-location_id-scheme = `0088`.
    result-delivery-date = `20270110`.
    CLEAR result-delivery-address.
    result-delivery-address-line1 = `Dock 4`.
    result-delivery-address-city = `Hamburg`.
    result-delivery-address-post_code = `20097`.
    result-delivery-address-country = `DE`.
    result-period_start = `20270101`.
    result-period_end = `20270131`.
    CLEAR result-payment.
    result-payment-means_code = `58`.
    result-payment-means_text = `SEPA credit transfer`.
    result-payment-remittance = `RE-2027-0001`.
    CLEAR temp23.
    temp24-id = `DE02120300000000202051`.
    temp24-name = `ACME GmbH`.
    temp24-provider_id = `BYLADEM1001`.
    INSERT temp24 INTO TABLE temp23.
    result-payment-t_account = temp23.
    CLEAR result-payment-card.
    result-payment-card-number = `1234`.
    result-payment-card-holder = `Example Person`.
    CLEAR result-payment-mandate.
    result-payment-mandate-id = `MANDATE-1`.
    result-payment-mandate-creditor_id = `DE98ZZZ09999999999`.
    result-payment-mandate-debited_account = `DE02500105170137075030`.
    result-payment-terms = `30 days net`.
    CLEAR temp9.
    CLEAR temp10.
    temp10-charge = abap_false.
    temp10-amount = `10.00`.
    temp10-base_amount = `1200.00`.
    temp10-percent = 1.
    temp10-vat_category = `S`.
    temp10-vat_rate = 19.
    temp10-reason = `Discount`.
    temp10-reason_code = `95`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-charge = abap_true.
    temp10-amount = `20.00`.
    temp10-vat_category = `S`.
    temp10-vat_rate = 19.
    temp10-reason = `Freight`.
    temp10-reason_code = `FC`.
    INSERT temp10 INTO TABLE temp9.
    result-t_allowance_charge = temp9.
    CLEAR result-totals.
    result-totals-line_total = `1200.00`.
    result-totals-allowance_total = `10.00`.
    result-totals-charge_total = `20.00`.
    result-totals-net_total = `1210.00`.
    result-totals-vat_total = `229.90`.
    result-totals-vat_total_tax_currency = `229.90`.
    result-totals-gross_total = `1439.90`.
    result-totals-paid = `0.00`.
    result-totals-rounding = `0.00`.
    result-totals-due = `1439.90`.
    CLEAR temp11.
    temp12-taxable_amount = `1210.00`.
    temp12-tax_amount = `229.90`.
    temp12-category = `S`.
    temp12-rate = 19.
    INSERT temp12 INTO TABLE temp11.
    result-t_vat = temp11.
    CLEAR temp13.
    temp14-id = `TS-1`.
    temp14-description = `Timesheet`.
    temp14-uri = `https://acme.example/ts/1`.
    temp14-content = `25504446`.
    temp14-mime_code = `application/pdf`.
    temp14-filename = `ts.pdf`.
    INSERT temp14 INTO TABLE temp13.
    result-t_attachment = temp13.
    CLEAR temp15.
    temp16-id = `1`.
    temp16-note = `Spare part`.
    CLEAR temp16-object_id.
    temp16-object_id-id = `OBJ-L1`.
    temp16-object_id-scheme = `AAA`.
    temp16-quantity = 12.
    temp16-unit = `C62`.
    temp16-net_amount = `1200.00`.
    temp16-order_line_ref = `10`.
    temp16-accounting_ref = `4711-0002`.
    temp16-period_start = `20270101`.
    temp16-period_end = `20270131`.
    CLEAR temp25.
    temp26-charge = abap_false.
    temp26-amount = `0.00`.
    temp26-base_amount = `1200.00`.
    temp26-percent = 0.
    temp26-reason = `None`.
    temp26-reason_code = `95`.
    INSERT temp26 INTO TABLE temp25.
    temp16-t_allowance_charge = temp25.
    temp16-net_price = `100.00`.
    temp16-price_discount = `5.00`.
    temp16-gross_price = `105.00`.
    temp16-price_base_quantity = 1.
    temp16-price_base_unit = `C62`.
    temp16-vat_category = `S`.
    temp16-vat_rate = 19.
    temp16-name = `Pump`.
    temp16-description = `Centrifugal pump`.
    temp16-seller_item_id = `P-100`.
    temp16-buyer_item_id = `B-200`.
    CLEAR temp16-standard_id.
    temp16-standard_id-id = `4012345000009`.
    temp16-standard_id-scheme = `0160`.
    CLEAR temp27.
    temp28-id = `42121500`.
    temp28-scheme = `MP`.
    temp28-version = `25`.
    INSERT temp28 INTO TABLE temp27.
    temp16-t_classification = temp27.
    temp16-origin_country = `DE`.
    CLEAR temp29.
    temp30-name = `Colour`.
    temp30-value = `Blue`.
    INSERT temp30 INTO TABLE temp29.
    temp16-t_attribute = temp29.
    INSERT temp16 INTO TABLE temp15.
    result-t_line = temp15.


  ENDMETHOD.

  METHOD assert_round_trip.

    DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_expected LIKE invoice.
    ls_read = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_ubl=>write(
                                                          invoice = invoice
                                                          profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

    " what the writer adds or leaves out: BT-24 of the profile; BT-111 is written only
    " when the VAT accounting currency differs from the invoice currency
    ls_expected = invoice.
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

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp13 TYPE zabapdoc_cl_adoc_einv=>ty_t_preceding.
    DATA temp14 LIKE LINE OF temp13.
    ls_invoice = full( ).
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    CLEAR temp13.
    temp14-number = `RE-2026-0099`.
    temp14-issue_date = `20261201`.
    INSERT temp14 INTO TABLE temp13.
    temp14-number = `RE-2026-0100`.
    temp14-issue_date = `20261202`.
    INSERT temp14 INTO TABLE temp13.
    ls_invoice-t_preceding = temp13.

    assert_round_trip( ls_invoice ).

  ENDMETHOD.

  METHOD read_other_prefixes.

    DATA lv_xml TYPE string.
    DATA lv_other LIKE lv_xml.
    lv_xml = xml( minimal( ) ).
    lv_other = lv_xml.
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

    DATA lv_xml TYPE string.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp15 TYPE string_table.
    lv_xml = replace( val  = xml( minimal( ) )
                            sub  = `<cbc:BuyerReference>`
                            with = `<cbc:LineCountNumeric>1</cbc:LineCountNumeric><cbc:BuyerReference>` ).

    ls_invoice = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

    CLEAR temp15.
    INSERT `/Invoice/LineCountNumeric` INTO TABLE temp15.
    cl_abap_unit_assert=>assert_equals( exp = temp15
                                        act = zabapdoc_cl_adoc_einv_ubl=>skipped( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `04011000-12345-34`
                                        act = ls_invoice-buyer_reference ).

  ENDMETHOD.

  METHOD read_values_on_own_lines.

    " every code, identifier, number, date and indicator on a line of its own, indented,
    " as some serializers write it. XML Schema collapses the white space around them, and
    " the rules of EN 16931 compare with normalize-space( ): it is the same invoice
    DATA lv_xml TYPE string.
    DATA lv_wrapped TYPE string.
    DATA ls_expected TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    lv_xml = xml( full( ) ).
    lv_wrapped = replace( val   = lv_xml
                                regex = `(<[a-z]+:[A-Za-z]*(Code|ID|Amount|Quantity|Percent|Numeric|Date|DateTimeString|Indicator)( [^>]*)?>)([^<>]+)</`
                                with  = |$1\n      $4\n    </|
                                occ   = 0 ).
    cl_abap_unit_assert=>assert_differs( exp = lv_xml
                                         act = lv_wrapped ).

    ls_expected = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).
    ls_invoice = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_wrapped ) ).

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
    DATA lv_xml TYPE string.
    DATA lv_blank TYPE string.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lv_terms TYPE string.
    lv_xml = xml( minimal( ) ).
    lv_blank = replace( val  = lv_xml
                              sub  = `<cbc:RegistrationName>ACME GmbH</cbc:RegistrationName>`
                              with = |<cbc:RegistrationName> \n </cbc:RegistrationName>| ).
    cl_abap_unit_assert=>assert_differs( exp = lv_xml
                                         act = lv_blank ).

    ls_invoice = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_blank ) ).

    cl_abap_unit_assert=>assert_initial( ls_invoice-seller-name ).
    cl_abap_unit_assert=>assert_equals( exp = `Example AG`
                                        act = ls_invoice-buyer-name ).

    " a text keeps its white space: BR-DE-18 asks for the line feed behind a discount line
    lv_terms = replace( val  = lv_xml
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
    DATA lv_xml TYPE string.
    DATA temp17 TYPE string_table.
    DATA lt_zone LIKE temp17.
    DATA lv_zone LIKE LINE OF lt_zone.
      DATA lv_zoned TYPE string.
      DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp19 TYPE string_table.
    lv_xml = xml( minimal( ) ).
    CLEAR temp17.
    INSERT `Z` INTO TABLE temp17.
    INSERT `+01:00` INTO TABLE temp17.
    INSERT `-05:00` INTO TABLE temp17.
    lt_zone = temp17.
    LOOP AT lt_zone INTO lv_zone.
      lv_zoned = replace( val  = lv_xml
                                sub  = `<cbc:IssueDate>2027-01-15</cbc:IssueDate>`
                                with = |<cbc:IssueDate>2027-01-15{ lv_zone }</cbc:IssueDate>| ).
      cl_abap_unit_assert=>assert_differs( exp = lv_xml
                                           act = lv_zoned ).

      ls_invoice = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_zoned ) ).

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
    CLEAR temp19.
    INSERT `/Invoice/IssueDate 2027-01-15T10:00` INTO TABLE temp19.
    cl_abap_unit_assert=>assert_equals( exp = temp19
                                        act = zabapdoc_cl_adoc_einv_ubl=>skipped( ) ).

  ENDMETHOD.

  METHOD read_not_a_date.

    " a date that is no day of the calendar is no date
    DATA lv_xml TYPE string.
    DATA temp21 TYPE string_table.
    DATA lt_text LIKE temp21.
    DATA lv_text LIKE LINE OF lt_text.
      DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
      DATA temp23 TYPE string_table.
      DATA temp17 LIKE LINE OF temp23.
    lv_xml = xml( minimal( ) ).
    CLEAR temp21.
    INSERT `2027-02-29` INTO TABLE temp21.
    INSERT `2027-04-31` INTO TABLE temp21.
    INSERT `2027-13-01` INTO TABLE temp21.
    INSERT `2027-00-10` INTO TABLE temp21.
    INSERT `2-27-01-15` INTO TABLE temp21.
    lt_text = temp21.
    LOOP AT lt_text INTO lv_text.
      ls_invoice = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string(
          replace( val  = lv_xml
                   sub  = `<cbc:IssueDate>2027-01-15<`
                   with = |<cbc:IssueDate>{ lv_text }<| ) ) ).
      cl_abap_unit_assert=>assert_initial( act = ls_invoice-issue_date
                                           msg = lv_text ).
      CLEAR temp23.
      temp17 = |/Invoice/IssueDate { lv_text }|.
      INSERT temp17 INTO TABLE temp23.
      cl_abap_unit_assert=>assert_equals( exp = temp23
                                          act = zabapdoc_cl_adoc_einv_ubl=>skipped( ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD read_scheme_case.

    " the reference validators compare the tax scheme VAT and the scheme SEPA of the
    " creditor identifier (BT-90) in upper case: `vat` and `sepa` are the same
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lv_xml TYPE string.
    DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = minimal( ).
    CLEAR ls_invoice-payment-mandate.
    ls_invoice-payment-mandate-id = `M-1`.
    ls_invoice-payment-mandate-creditor_id = `DE98ZZZ09999999999`.
    lv_xml = replace( val  = xml( ls_invoice )
                            sub  = `<cbc:ID>VAT</cbc:ID>`
                            with = `<cbc:ID>vat</cbc:ID>`
                            occ  = 0 ).
    lv_xml = replace( val  = lv_xml
                      sub  = `schemeID="SEPA"`
                      with = `schemeID="sepa"` ).

    ls_read = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-seller
                                        act = ls_read-seller ).
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-payment-mandate
                                        act = ls_read-payment-mandate ).

  ENDMETHOD.

  METHOD read_note_hash.

    " UBL has no element for the subject code of a note (BT-21): it stands as #code#
    " before the text, a code of UNTDID 4451 (BR-CL-08). A note that only starts with a
    " word between two hashes has no subject code - the text is the whole note
    DATA lv_xml TYPE string.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp25 TYPE zabapdoc_cl_adoc_einv=>ty_t_note.
    DATA temp26 LIKE LINE OF temp25.
    DATA temp4 TYPE xsdboolean.
    lv_xml = replace( val  = xml( minimal( ) )
                            sub  = `<cbc:DocumentCurrencyCode>`
                            with = `<cbc:Note>#AAI#General information</cbc:Note>` &&
                                   `<cbc:Note>#1 of 2# partial delivery</cbc:Note><cbc:DocumentCurrencyCode>` ).

    ls_invoice = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

    CLEAR temp25.
    CLEAR temp26.
    temp26-subject_code = `AAI`.
    temp26-text = `General information`.
    INSERT temp26 INTO TABLE temp25.
    CLEAR temp26.
    temp26-text = `#1 of 2# partial delivery`.
    INSERT temp26 INTO TABLE temp25.
    cl_abap_unit_assert=>assert_equals(
        exp = temp25
        act = ls_invoice-t_note ).
    " and no rule is broken: the reference validators accept the file
    cl_abap_unit_assert=>assert_initial(
        zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ) ).
    " written again, the note is the same
    temp4 = boolc( xml( ls_invoice ) CS `<cbc:Note>#1 of 2# partial delivery</cbc:Note>` ).
    cl_abap_unit_assert=>assert_true( temp4 ).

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
