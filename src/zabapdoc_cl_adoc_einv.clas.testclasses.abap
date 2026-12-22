CLASS ltcl_einv DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES ty_s_invoice_alias TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    METHODS product            FOR TESTING.
    METHODS model_full_invoice FOR TESTING.
    METHODS model_amount_types FOR TESTING.
    METHODS finding_types      FOR TESTING.
    METHODS write_cii          FOR TESTING.
    METHODS write_ubl          FOR TESTING.
    METHODS write_unknown_syntax FOR TESTING.
    METHODS write_unknown_profile FOR TESTING.

    METHODS calculate_half_cent        FOR TESTING.
    METHODS calculate_vat_rates        FOR TESTING.
    METHODS calculate_document_charges FOR TESTING.
    METHODS calculate_prepaid          FOR TESTING.
    METHODS read_cii                   FOR TESTING.
    METHODS round_trip_full_invoice    FOR TESTING.
    METHODS read_ubl                   FOR TESTING.
    METHODS both_syntaxes              FOR TESTING.
    METHODS decimals                   FOR TESTING.
    METHODS validate_valid             FOR TESTING.
    METHODS validate_profiles          FOR TESTING.
    METHODS validate_decimals          FOR TESTING.
    METHODS validate_invoice_profiles  FOR TESTING.
    METHODS validate_zugferd_subsets   FOR TESTING.
    METHODS validate_extended          FOR TESTING.
    METHODS readme_example             FOR TESTING.

    "! An invoice XRechnung accepts
    CLASS-METHODS xrechnung_invoice
      RETURNING
        VALUE(result) TYPE ty_s_invoice_alias.

    "! The XML with a third decimal behind every amount written with two
    CLASS-METHODS third_decimal
      IMPORTING
        xml           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS read_other_root_raises     FOR TESTING.

    "! True when read( ) raises for the text
    CLASS-METHODS read_raises
      IMPORTING
        xml           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! True when write( ) raises for these parameters
    CLASS-METHODS raises
      IMPORTING
        syntax        TYPE string
        profile       TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! An invoice with every field of the model filled
    CLASS-METHODS full_invoice
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

ENDCLASS.


CLASS ltcl_einv IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-einvoice`
                                        act = zabapdoc_cl_adoc_einv=>product ).

  ENDMETHOD.

  METHOD full_invoice.
    DATA temp1 TYPE zabapdoc_cl_adoc_einv=>ty_t_note.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE zabapdoc_cl_adoc_einv=>ty_t_preceding.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp13 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp15 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp16 LIKE LINE OF temp15.
    DATA temp17 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp18 LIKE LINE OF temp17.
    DATA temp19 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp20 LIKE LINE OF temp19.
    DATA temp5 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp9 TYPE zabapdoc_cl_adoc_einv=>ty_t_attachment.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp11 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp12 LIKE LINE OF temp11.
    DATA temp21 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp22 LIKE LINE OF temp21.
    DATA temp23 TYPE zabapdoc_cl_adoc_einv=>ty_t_classification.
    DATA temp24 LIKE LINE OF temp23.
    DATA temp25 TYPE zabapdoc_cl_adoc_einv=>ty_t_attribute.
    DATA temp26 LIKE LINE OF temp25.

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
    CLEAR temp1.
    temp2-subject_code = `AAI`.
    temp2-text = `Thank you for your order.`.
    INSERT temp2 INTO TABLE temp1.
    temp2-subject_code = `REG`.
    temp2-text = `ACME GmbH, Example Street 1`.
    INSERT temp2 INTO TABLE temp1.
    result-t_note = temp1.
    result-business_process = `urn:fdc:example.com:process:01`.
    CLEAR temp3.
    temp4-number = `RE-2026-0099`.
    temp4-issue_date = `20261201`.
    INSERT temp4 INTO TABLE temp3.
    result-t_preceding = temp3.
    CLEAR result-seller.
    result-seller-name = `ACME GmbH`.
    result-seller-trading_name = `ACME`.
    CLEAR temp13.
    temp14-id = `4000001123452`.
    temp14-scheme = `0088`.
    INSERT temp14 INTO TABLE temp13.
    result-seller-t_id = temp13.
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
    CLEAR temp15.
    temp16-id = `B-100`.
    INSERT temp16 INTO TABLE temp15.
    result-buyer-t_id = temp15.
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
    CLEAR temp17.
    temp18-id = `P-1`.
    INSERT temp18 INTO TABLE temp17.
    result-payee-t_id = temp17.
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
    CLEAR temp19.
    temp20-id = `DE02120300000000202051`.
    temp20-name = `ACME GmbH`.
    temp20-provider_id = `BYLADEM1001`.
    INSERT temp20 INTO TABLE temp19.
    result-payment-t_account = temp19.
    CLEAR result-payment-card.
    result-payment-card-number = `1234`.
    result-payment-card-holder = `Example Person`.
    CLEAR result-payment-mandate.
    result-payment-mandate-id = `MANDATE-1`.
    result-payment-mandate-creditor_id = `DE98ZZZ09999999999`.
    result-payment-mandate-debited_account = `DE02500105170137075030`.
    result-payment-terms = `30 days net`.
    CLEAR temp5.
    CLEAR temp6.
    temp6-charge = abap_false.
    temp6-amount = `10.00`.
    temp6-base_amount = `1200.00`.
    temp6-percent = 1.
    temp6-vat_category = `S`.
    temp6-vat_rate = 19.
    temp6-reason = `Discount`.
    temp6-reason_code = `95`.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-charge = abap_true.
    temp6-amount = `20.00`.
    temp6-vat_category = `S`.
    temp6-vat_rate = 19.
    temp6-reason = `Freight`.
    temp6-reason_code = `FC`.
    INSERT temp6 INTO TABLE temp5.
    result-t_allowance_charge = temp5.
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
    CLEAR temp7.
    temp8-taxable_amount = `1210.00`.
    temp8-tax_amount = `229.90`.
    temp8-category = `S`.
    temp8-rate = 19.
    INSERT temp8 INTO TABLE temp7.
    result-t_vat = temp7.
    CLEAR temp9.
    temp10-id = `TS-1`.
    temp10-description = `Timesheet`.
    temp10-uri = `https://acme.example/ts/1`.
    temp10-content = `25504446`.
    temp10-mime_code = `application/pdf`.
    temp10-filename = `ts.pdf`.
    INSERT temp10 INTO TABLE temp9.
    result-t_attachment = temp9.
    CLEAR temp11.
    temp12-id = `1`.
    temp12-note = `Spare part`.
    CLEAR temp12-object_id.
    temp12-object_id-id = `OBJ-L1`.
    temp12-object_id-scheme = `AAA`.
    temp12-quantity = 12.
    temp12-unit = `C62`.
    temp12-net_amount = `1200.00`.
    temp12-order_line_ref = `10`.
    temp12-accounting_ref = `4711-0002`.
    temp12-period_start = `20270101`.
    temp12-period_end = `20270131`.
    CLEAR temp21.
    temp22-charge = abap_false.
    temp22-amount = `0.00`.
    temp22-base_amount = `1200.00`.
    temp22-percent = 0.
    temp22-reason = `None`.
    temp22-reason_code = `95`.
    INSERT temp22 INTO TABLE temp21.
    temp12-t_allowance_charge = temp21.
    temp12-net_price = `100.00`.
    temp12-price_discount = `5.00`.
    temp12-gross_price = `105.00`.
    temp12-price_base_quantity = 1.
    temp12-price_base_unit = `C62`.
    temp12-vat_category = `S`.
    temp12-vat_rate = 19.
    temp12-name = `Pump`.
    temp12-description = `Centrifugal pump`.
    temp12-seller_item_id = `P-100`.
    temp12-buyer_item_id = `B-200`.
    CLEAR temp12-standard_id.
    temp12-standard_id-id = `4012345000009`.
    temp12-standard_id-scheme = `0160`.
    CLEAR temp23.
    temp24-id = `42121500`.
    temp24-scheme = `MP`.
    temp24-version = `25`.
    INSERT temp24 INTO TABLE temp23.
    temp12-t_classification = temp23.
    temp12-origin_country = `DE`.
    CLEAR temp25.
    temp26-name = `Colour`.
    temp26-value = `Blue`.
    INSERT temp26 INTO TABLE temp25.
    temp12-t_attribute = temp25.
    INSERT temp12 INTO TABLE temp11.
    result-t_line = temp11.

  ENDMETHOD.

  METHOD model_full_invoice.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp1> LIKE LINE OF ls_invoice-t_line.
    DATA temp2 LIKE sy-tabix.
    ls_invoice = full_invoice( ).

    cl_abap_unit_assert=>assert_equals( exp = `RE-2027-0001`
                                        act = ls_invoice-number ).
    cl_abap_unit_assert=>assert_equals( exp = `ACME GmbH`
                                        act = ls_invoice-seller-name ).
    cl_abap_unit_assert=>assert_equals( exp = `DE`
                                        act = ls_invoice-seller-address-country ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_invoice-t_line ) ).
    temp2 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Pump`
                                        act = <temp1>-name ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_invoice-t_allowance_charge ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1439.90`
                                        act = ls_invoice-totals-due ).

  ENDMETHOD.

  METHOD model_amount_types.

    DATA lv_amount   TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA lv_quantity TYPE zabapdoc_cl_adoc_einv=>ty_quantity.
    DATA lv_price    TYPE zabapdoc_cl_adoc_einv=>ty_price.

    lv_amount = `1234.565`.
    lv_quantity = `1.123456`.
    lv_price = `0.000001`.

    " an amount holds 2 decimals and rounds half up, a quantity and a price hold 6
    cl_abap_unit_assert=>assert_equals( exp = `1234.57`
                                        act = lv_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `1.123456`
                                        act = lv_quantity ).
    cl_abap_unit_assert=>assert_equals( exp = `0.000001`
                                        act = lv_price ).

  ENDMETHOD.

  METHOD finding_types.

    DATA temp3 TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp4 LIKE LINE OF temp3.
    DATA lt_finding LIKE temp3.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_finding.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_finding.
    DATA temp8 LIKE sy-tabix.
    CLEAR temp3.
    temp4-rule = `BR-01`.
    temp4-severity = zabapdoc_cl_adoc_einv=>severity-error.
    temp4-term = `BT-24`.
    temp4-path = `SPECIFICATION_ID`.
    temp4-text = `The specification identifier is missing.`.
    INSERT temp4 INTO TABLE temp3.
    temp4-rule = `BR-DE-1`.
    temp4-severity = zabapdoc_cl_adoc_einv=>severity-warning.
    temp4-term = `BG-16`.
    temp4-path = `PAYMENT`.
    temp4-text = `Example warning.`.
    INSERT temp4 INTO TABLE temp3.
    lt_finding = temp3.

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_finding ) ).
    temp6 = sy-tabix.
    READ TABLE lt_finding INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `ERROR`
                                        act = <temp5>-severity ).
    temp8 = sy-tabix.
    READ TABLE lt_finding INDEX 2 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `WARNING`
                                        act = <temp7>-severity ).
    cl_abap_unit_assert=>assert_differs( exp = zabapdoc_cl_adoc_einv=>severity-error
                                         act = zabapdoc_cl_adoc_einv=>severity-warning ).

  ENDMETHOD.

  METHOD write_cii.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lv_xml TYPE xstring.
    ls_invoice = full_invoice( ).

    lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                  syntax  = `cii`
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).

    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_cii=>write(
                                                  invoice = ls_invoice
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung )
                                        act = lv_xml ).
    " CII is the default syntax
    cl_abap_unit_assert=>assert_equals( exp = lv_xml
                                        act = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                                             profile = `XRECHNUNG` ) ).

  ENDMETHOD.

  METHOD raises.

    TRY.
        zabapdoc_cl_adoc_einv=>write( invoice = full_invoice( )
                                       syntax  = syntax
                                       profile = profile ).
      CATCH zabapdoc_cx_adoc_einv_error.
        result = abap_true.
    ENDTRY.

  ENDMETHOD.

  METHOD write_ubl.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = full_invoice( ).

    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_ubl=>write(
                                                  invoice = ls_invoice
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-en16931 )
                                        act = zabapdoc_cl_adoc_einv=>write(
                                                  invoice = ls_invoice
                                                  syntax  = `ubl`
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD write_unknown_syntax.

    cl_abap_unit_assert=>assert_true( raises( syntax  = `EDIFACT`
                                              profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD write_unknown_profile.

    cl_abap_unit_assert=>assert_true( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                              profile = `NONE` ) ).
    " the profiles of ZUGFeRD: CII only
    cl_abap_unit_assert=>assert_false( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                               profile = zabapdoc_cl_adoc_einv=>profiles-basic ) ).
    cl_abap_unit_assert=>assert_true( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                              profile = zabapdoc_cl_adoc_einv=>profiles-minimum ) ).
    cl_abap_unit_assert=>assert_false( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                               profile = zabapdoc_cl_adoc_einv=>profiles-extended ) ).
    cl_abap_unit_assert=>assert_true( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                              profile = zabapdoc_cl_adoc_einv=>profiles-extended ) ).
    cl_abap_unit_assert=>assert_true( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                              profile = `NONE` ) ).
    cl_abap_unit_assert=>assert_false( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                               profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD calculate_half_cent.

    DATA temp9 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp14 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp16 LIKE LINE OF temp14.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp10> LIKE LINE OF ls_invoice-t_line.
    DATA temp11 LIKE sy-tabix.
    FIELD-SYMBOLS <temp12> LIKE LINE OF ls_invoice-t_line.
    DATA temp13 LIKE sy-tabix.
    FIELD-SYMBOLS <temp14> LIKE LINE OF ls_invoice-t_line.
    DATA temp15 LIKE sy-tabix.
    FIELD-SYMBOLS <temp16> LIKE LINE OF ls_invoice-t_line.
    DATA temp17 LIKE sy-tabix.
    FIELD-SYMBOLS <temp18> LIKE LINE OF ls_invoice-t_vat.
    DATA temp19 LIKE sy-tabix.
    FIELD-SYMBOLS <temp20> LIKE LINE OF ls_invoice-t_vat.
    DATA temp21 LIKE sy-tabix.
    DATA temp22 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp18 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp20 LIKE LINE OF temp18.
    FIELD-SYMBOLS <temp23> LIKE LINE OF ls_invoice-t_vat.
    DATA temp24 LIKE sy-tabix.
    CLEAR temp9.
    CLEAR temp14.
    CLEAR temp16.
    temp16-id = `1`.
    temp16-quantity = 1.
    temp16-net_price = `0.125`.
    temp16-vat_category = `S`.
    temp16-vat_rate = 19.
    INSERT temp16 INTO TABLE temp14.
    CLEAR temp16.
    temp16-id = `2`.
    temp16-quantity = -1.
    temp16-net_price = `0.125`.
    temp16-vat_category = `S`.
    temp16-vat_rate = 19.
    INSERT temp16 INTO TABLE temp14.
    CLEAR temp16.
    temp16-id = `3`.
    temp16-quantity = 3.
    temp16-gross_price = `1.215`.
    temp16-price_discount = `0.1`.
    temp16-price_base_quantity = 2.
    temp16-vat_category = `S`.
    temp16-vat_rate = 7.
    INSERT temp16 INTO TABLE temp14.
    CLEAR temp16.
    temp16-id = `4`.
    temp16-quantity = 1.
    temp16-net_price = `0.50`.
    temp16-vat_category = `S`.
    temp16-vat_rate = 16.
    INSERT temp16 INTO TABLE temp14.
    temp9-t_line = temp14.
    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( temp9 ).

    temp11 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0.13`
                                        act = <temp10>-net_amount ).
    temp13 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 2 ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `-0.13`
                                        act = <temp12>-net_amount ).
    temp15 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 3 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `1.115`
                                        act = <temp14>-net_price ).
    temp17 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 3 ASSIGNING <temp16>.
    sy-tabix = temp17.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `1.67`
                                        act = <temp16>-net_amount ).
    " 0.13 - 0.13 = 0.00 at 19 %, 1.67 at 7 % = 0.1169, 0.50 at 16 % = 0.08
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( ls_invoice-t_vat ) ).
    temp19 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 2 ASSIGNING <temp18>.
    sy-tabix = temp19.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0.12`
                                        act = <temp18>-tax_amount ).
    temp21 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 3 ASSIGNING <temp20>.
    sy-tabix = temp21.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0.08`
                                        act = <temp20>-tax_amount ).

    CLEAR temp22.
    CLEAR temp18.
    temp20-id = `1`.
    temp20-quantity = 1.
    temp20-net_price = `0.50`.
    temp20-vat_category = `S`.
    temp20-vat_rate = 19.
    INSERT temp20 INTO TABLE temp18.
    temp22-t_line = temp18.
    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( temp22 ).

    temp24 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0.10`
                                        act = <temp23>-tax_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `0.60`
                                        act = ls_invoice-totals-gross_total ).

  ENDMETHOD.

  METHOD calculate_vat_rates.

    DATA temp25 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp21 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp22 LIKE LINE OF temp21.
    DATA temp23 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp24 LIKE LINE OF temp23.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp26 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp27 LIKE LINE OF temp26.
    DATA temp28 TYPE zabapdoc_cl_adoc_einv=>ty_s_totals.
    CLEAR temp25.
    CLEAR temp21.
    temp22-id = `1`.
    temp22-quantity = 1.
    temp22-net_price = `100.00`.
    temp22-vat_category = `S`.
    temp22-vat_rate = 19.
    INSERT temp22 INTO TABLE temp21.
    temp22-id = `2`.
    temp22-quantity = 3.
    temp22-net_price = `20.00`.
    temp22-vat_category = `S`.
    temp22-vat_rate = 7.
    INSERT temp22 INTO TABLE temp21.
    temp22-id = `3`.
    temp22-quantity = 1.
    temp22-net_price = `50.00`.
    temp22-vat_category = `E`.
    temp22-vat_rate = 0.
    INSERT temp22 INTO TABLE temp21.
    temp22-id = `4`.
    temp22-quantity = 2.
    temp22-net_price = `10.00`.
    temp22-vat_category = `S`.
    temp22-vat_rate = 19.
    INSERT temp22 INTO TABLE temp21.
    temp25-t_line = temp21.
    CLEAR temp23.
    temp24-category = `E`.
    temp24-rate = 0.
    temp24-exemption_reason = `Exempt training service`.
    INSERT temp24 INTO TABLE temp23.
    temp25-t_vat = temp23.
    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( temp25 ).

    CLEAR temp26.
    CLEAR temp27.
    temp27-taxable_amount = `120.00`.
    temp27-tax_amount = `22.80`.
    temp27-category = `S`.
    temp27-rate = 19.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-taxable_amount = `60.00`.
    temp27-tax_amount = `4.20`.
    temp27-category = `S`.
    temp27-rate = 7.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-taxable_amount = `50.00`.
    temp27-tax_amount = `0.00`.
    temp27-category = `E`.
    temp27-rate = 0.
    temp27-exemption_reason = `Exempt training service`.
    INSERT temp27 INTO TABLE temp26.
    cl_abap_unit_assert=>assert_equals(
        exp = temp26
        act = ls_invoice-t_vat ).
    CLEAR temp28.
    temp28-line_total = `230.00`.
    temp28-net_total = `230.00`.
    temp28-vat_total = `27.00`.
    temp28-gross_total = `257.00`.
    temp28-due = `257.00`.
    cl_abap_unit_assert=>assert_equals(
        exp = temp28
        act = ls_invoice-totals ).

  ENDMETHOD.

  METHOD calculate_document_charges.

    DATA temp29 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp25 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp26 LIKE LINE OF temp25.
    DATA temp32 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp34 LIKE LINE OF temp32.
    DATA temp36 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp41 LIKE LINE OF temp36.
    DATA temp27 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp28 LIKE LINE OF temp27.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp30> LIKE LINE OF ls_invoice-t_line.
    DATA temp31 LIKE sy-tabix.
    FIELD-SYMBOLS <temp29> LIKE LINE OF <temp30>-t_allowance_charge.
    DATA temp30 LIKE sy-tabix.
    FIELD-SYMBOLS <temp32> LIKE LINE OF ls_invoice-t_line.
    DATA temp33 LIKE sy-tabix.
    FIELD-SYMBOLS <temp34> LIKE LINE OF ls_invoice-t_line.
    DATA temp35 LIKE sy-tabix.
    FIELD-SYMBOLS <temp36> LIKE LINE OF ls_invoice-t_allowance_charge.
    DATA temp37 LIKE sy-tabix.
    DATA temp38 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp39 LIKE LINE OF temp38.
    DATA temp40 TYPE zabapdoc_cl_adoc_einv=>ty_s_totals.
    CLEAR temp29.
    CLEAR temp25.
    temp26-id = `1`.
    temp26-quantity = 10.
    temp26-net_price = `50.00`.
    temp26-vat_category = `S`.
    temp26-vat_rate = 19.
    CLEAR temp32.
    temp34-charge = abap_false.
    temp34-base_amount = `500.00`.
    temp34-percent = 5.
    INSERT temp34 INTO TABLE temp32.
    temp26-t_allowance_charge = temp32.
    INSERT temp26 INTO TABLE temp25.
    temp26-id = `2`.
    temp26-quantity = 2.
    temp26-net_price = `120.00`.
    temp26-vat_category = `S`.
    temp26-vat_rate = 19.
    CLEAR temp36.
    temp41-charge = abap_true.
    temp41-amount = `10.00`.
    INSERT temp41 INTO TABLE temp36.
    temp26-t_allowance_charge = temp36.
    INSERT temp26 INTO TABLE temp25.
    temp29-t_line = temp25.
    CLEAR temp27.
    CLEAR temp28.
    temp28-charge = abap_false.
    temp28-base_amount = `725.00`.
    temp28-percent = 10.
    temp28-vat_category = `S`.
    temp28-vat_rate = 19.
    INSERT temp28 INTO TABLE temp27.
    CLEAR temp28.
    temp28-charge = abap_true.
    temp28-amount = `15.00`.
    temp28-vat_category = `S`.
    temp28-vat_rate = 19.
    INSERT temp28 INTO TABLE temp27.
    temp29-t_allowance_charge = temp27.
    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( temp29 ).

    temp31 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp30>.
    sy-tabix = temp31.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp30 = sy-tabix.
    READ TABLE <temp30>-t_allowance_charge INDEX 1 ASSIGNING <temp29>.
    sy-tabix = temp30.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `25.00`
                                        act = <temp29>-amount ).
    temp33 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `475.00`
                                        act = <temp32>-net_amount ).
    temp35 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 2 ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `250.00`
                                        act = <temp34>-net_amount ).
    temp37 = sy-tabix.
    READ TABLE ls_invoice-t_allowance_charge INDEX 1 ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `72.50`
                                        act = <temp36>-amount ).
    " 667.50 at 19 % = 126.825: half a cent, up
    CLEAR temp38.
    temp39-taxable_amount = `667.50`.
    temp39-tax_amount = `126.83`.
    temp39-category = `S`.
    temp39-rate = 19.
    INSERT temp39 INTO TABLE temp38.
    cl_abap_unit_assert=>assert_equals(
        exp = temp38
        act = ls_invoice-t_vat ).
    CLEAR temp40.
    temp40-line_total = `725.00`.
    temp40-allowance_total = `72.50`.
    temp40-charge_total = `15.00`.
    temp40-net_total = `667.50`.
    temp40-vat_total = `126.83`.
    temp40-gross_total = `794.33`.
    temp40-due = `794.33`.
    cl_abap_unit_assert=>assert_equals(
        exp = temp40
        act = ls_invoice-totals ).

  ENDMETHOD.

  METHOD calculate_prepaid.

    DATA temp41 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp31 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp32 LIKE LINE OF temp31.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp42 TYPE zabapdoc_cl_adoc_einv=>ty_s_totals.
    CLEAR temp41.
    CLEAR temp31.
    temp32-id = `1`.
    temp32-quantity = 12.
    temp32-net_price = `100.00`.
    temp32-vat_category = `S`.
    temp32-vat_rate = 19.
    INSERT temp32 INTO TABLE temp31.
    temp41-t_line = temp31.
    CLEAR temp41-totals.
    temp41-totals-paid = `500.00`.
    temp41-totals-rounding = `0.01`.
    temp41-totals-line_total = `999.99`.
    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( temp41 ).

    CLEAR temp42.
    temp42-line_total = `1200.00`.
    temp42-net_total = `1200.00`.
    temp42-vat_total = `228.00`.
    temp42-gross_total = `1428.00`.
    temp42-paid = `500.00`.
    temp42-rounding = `0.01`.
    temp42-due = `928.01`.
    cl_abap_unit_assert=>assert_equals(
        exp = temp42
        act = ls_invoice-totals ).

  ENDMETHOD.

  METHOD read_cii.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lv_xml TYPE xstring.
    ls_invoice = full_invoice( ).
    lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).

    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_cii=>read( lv_xml )
                                        act = zabapdoc_cl_adoc_einv=>read( lv_xml ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-number
                                        act = zabapdoc_cl_adoc_einv=>read( lv_xml )-number ).

  ENDMETHOD.

  METHOD read_raises.

    TRY.
        zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( xml ) ).
      CATCH zabapdoc_cx_adoc_einv_error.
        result = abap_true.
    ENDTRY.

  ENDMETHOD.

  METHOD read_ubl.

    DATA lv_xml TYPE xstring.
    lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = full_invoice( )
                                                  syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).

    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_ubl=>read( lv_xml )
                                        act = zabapdoc_cl_adoc_einv=>read( lv_xml ) ).
    cl_abap_unit_assert=>assert_false( read_raises(
        `<CreditNote xmlns="urn:oasis:names:specification:ubl:schema:xsd:CreditNote-2"><ID>1</ID></CreditNote>` ) ).

  ENDMETHOD.

  METHOD both_syntaxes.

    " written as CII and read, written as UBL and read: the same data
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = full_invoice( ).
    DO 2 TIMES.
      IF sy-index = 2.
        ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
      ENDIF.
      cl_abap_unit_assert=>assert_equals(
          exp = zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv=>write(
                                                  invoice = ls_invoice
                                                  syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) )
          act = zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv=>write(
                                                  invoice = ls_invoice
                                                  syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) )
          msg = ls_invoice-type_code ).
    ENDDO.

  ENDMETHOD.

  METHOD read_other_root_raises.

    cl_abap_unit_assert=>assert_true( read_raises( `<Order><ID>1</ID></Order>` ) ).

  ENDMETHOD.

  METHOD round_trip_full_invoice.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = full_invoice( ).

    ls_read = zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv=>write(
                                                      invoice = ls_invoice
                                                      profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

    " what the writer adds or leaves out: BT-24 of the profile; BT-111 is written only
    " when the VAT accounting currency differs from the invoice currency
    ls_invoice-specification_id = zabapdoc_cl_adoc_einv_cii=>guideline-en16931.
    CLEAR ls_invoice-totals-vat_total_tax_currency.
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice
                                        act = ls_read ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_cii=>skipped( ) ).

  ENDMETHOD.

  METHOD third_decimal.

    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp1.
    DATA temp43 LIKE LINE OF lt_part.
    DATA lr_part LIKE REF TO temp43.
      DATA lv_length TYPE i.
    SPLIT zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring( xml ) AT `<` INTO TABLE lt_part.
    LOOP AT lt_part REFERENCE INTO lr_part.
      lv_length = strlen( lr_part->* ).
      IF     lv_length > 3
         AND substring( val = lr_part->* off = lv_length - 3 len = 1 ) = `.`
         AND substring( val = lr_part->* off = lv_length - 2 ) CO `0123456789`.
        lr_part->* = |{ lr_part->* }1|.
      ENDIF.
    ENDLOOP.
    result = zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( concat_lines_of( table = lt_part
                                                                                          sep   = `<` ) ).

  ENDMETHOD.

  METHOD decimals.

    " every amount the rules BR-DEC-* are about
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp44> LIKE LINE OF ls_invoice-t_allowance_charge.
    DATA temp45 LIKE sy-tabix.
    FIELD-SYMBOLS <ls_line> TYPE zabapdoc_cl_adoc_einv=>ty_s_line.
    DATA temp46 TYPE zabapdoc_cl_adoc_einv=>ty_s_line_allowance_charge.
    DATA temp47 TYPE string_table.
    DATA lt_rule LIKE temp47.
      DATA temp49 TYPE string.
      DATA lv_syntax LIKE temp49.
      DATA lv_xml TYPE xstring.
      DATA temp50 TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
      DATA lt_finding LIKE temp50.
      DATA temp51 TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
      DATA lv_rule LIKE LINE OF lt_rule.
        DATA temp1 TYPE xsdboolean.
        DATA temp2 LIKE sy-subrc.
    ls_invoice = full_invoice( ).
    ls_invoice-tax_currency = `USD`.
    ls_invoice-totals-vat_total_tax_currency = `250.00`.
    ls_invoice-totals-paid = `1.00`.
    ls_invoice-totals-rounding = `0.01`.
    temp45 = sy-tabix.
    READ TABLE ls_invoice-t_allowance_charge INDEX 2 ASSIGNING <temp44>.
    sy-tabix = temp45.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp44>-base_amount = `200.00`.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <ls_line>.
    CLEAR temp46.
    temp46-charge = abap_true.
    temp46-amount = `5.00`.
    temp46-base_amount = `50.00`.
    temp46-reason = `Packing`.
    INSERT temp46
           INTO TABLE <ls_line>-t_allowance_charge.
    CLEAR temp47.
    INSERT `BR-DEC-01` INTO TABLE temp47.
    INSERT `BR-DEC-02` INTO TABLE temp47.
    INSERT `BR-DEC-05` INTO TABLE temp47.
    INSERT `BR-DEC-06` INTO TABLE temp47.
    INSERT `BR-DEC-09` INTO TABLE temp47.
    INSERT `BR-DEC-10` INTO TABLE temp47.
    INSERT `BR-DEC-11` INTO TABLE temp47.
    INSERT `BR-DEC-12` INTO TABLE temp47.
    INSERT `BR-DEC-13` INTO TABLE temp47.
    INSERT `BR-DEC-14` INTO TABLE temp47.
    INSERT `BR-DEC-15` INTO TABLE temp47.
    INSERT `BR-DEC-16` INTO TABLE temp47.
    INSERT `BR-DEC-17` INTO TABLE temp47.
    INSERT `BR-DEC-18` INTO TABLE temp47.
    INSERT `BR-DEC-19` INTO TABLE temp47.
    INSERT `BR-DEC-20` INTO TABLE temp47.
    INSERT `BR-DEC-23` INTO TABLE temp47.
    INSERT `BR-DEC-24` INTO TABLE temp47.
    INSERT `BR-DEC-25` INTO TABLE temp47.
    INSERT `BR-DEC-27` INTO TABLE temp47.
    INSERT `BR-DEC-28` INTO TABLE temp47.
    lt_rule = temp47.

    DO 2 TIMES.
      IF sy-index = 1.
        temp49 = zabapdoc_cl_adoc_einv=>syntaxes-cii.
      ELSE.
        temp49 = zabapdoc_cl_adoc_einv=>syntaxes-ubl.
      ENDIF.
      lv_syntax = temp49.
      lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                    syntax  = lv_syntax
                                                    profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).

      " as written: 2 decimals, no finding
      zabapdoc_cl_adoc_einv=>read( lv_xml ).
      IF sy-index = 1.
        temp50 = zabapdoc_cl_adoc_einv_cii=>findings( ).
      ELSE.
        temp50 = zabapdoc_cl_adoc_einv_ubl=>findings( ).
      ENDIF.
      lt_finding = temp50.
      cl_abap_unit_assert=>assert_initial( act = lt_finding
                                           msg = lv_syntax ).

      " 3 decimals: every rule
      zabapdoc_cl_adoc_einv=>read( third_decimal( lv_xml ) ).
      IF lv_syntax = zabapdoc_cl_adoc_einv=>syntaxes-cii.
        temp51 = zabapdoc_cl_adoc_einv_cii=>findings( ).
      ELSE.
        temp51 = zabapdoc_cl_adoc_einv_ubl=>findings( ).
      ENDIF.
      lt_finding = temp51.
      LOOP AT lt_rule INTO lv_rule.
        READ TABLE lt_finding WITH KEY rule = lv_rule TRANSPORTING NO FIELDS.
        temp2 = sy-subrc.
        temp1 = boolc( temp2 = 0 ).
        cl_abap_unit_assert=>assert_true( act = temp1
                                          msg = |{ lv_syntax }: { lv_rule }| ).
      ENDLOOP.
    ENDDO.

  ENDMETHOD.

  METHOD xrechnung_invoice.
    DATA temp42 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp43 LIKE LINE OF temp42.
    DATA temp33 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp34 LIKE LINE OF temp33.

    CLEAR result.
    result-number = `RE-2027-0001`.
    result-issue_date = `20270115`.
    result-type_code = `380`.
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
    CLEAR temp42.
    temp43-id = `DE91100000000123456789`.
    INSERT temp43 INTO TABLE temp42.
    result-payment-t_account = temp42.
    result-payment-terms = `Payable within 30 days net`.
    CLEAR temp33.
    temp34-id = `1`.
    temp34-name = `Pump`.
    temp34-quantity = 12.
    temp34-unit = `C62`.
    temp34-net_price = `100.00`.
    temp34-vat_category = `S`.
    temp34-vat_rate = 19.
    INSERT temp34 INTO TABLE temp33.
    result-t_line = temp33.
    result = zabapdoc_cl_adoc_einv=>calculate( result ).

  ENDMETHOD.

  METHOD validate_valid.
      DATA temp52 TYPE string.
      DATA lv_xml TYPE xstring.

    DO 2 TIMES.
      IF sy-index = 1.
        temp52 = zabapdoc_cl_adoc_einv=>syntaxes-cii.
      ELSE.
        temp52 = zabapdoc_cl_adoc_einv=>syntaxes-ubl.
      ENDIF.
      lv_xml = zabapdoc_cl_adoc_einv=>write(
                         invoice = xrechnung_invoice( )
                         syntax  = temp52
                         profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
      cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
    ENDDO.

  ENDMETHOD.

  METHOD validate_profiles.

    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp2 TYPE xsdboolean.
    DATA temp4 LIKE sy-subrc.
    DATA temp3 TYPE xsdboolean.
    DATA temp5 LIKE sy-subrc.
    ls_invoice = xrechnung_invoice( ).
    CLEAR ls_invoice-buyer_reference.

    " an XRechnung: its own rules - BR-DE-15 asks for the buyer reference
    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                                             invoice = ls_invoice
                                                             profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
    READ TABLE lt_finding WITH KEY rule = `BR-DE-15` TRANSPORTING NO FIELDS.
    temp4 = sy-subrc.
    temp2 = boolc( temp4 = 0 ).
    cl_abap_unit_assert=>assert_true( temp2 ).

    " the same as EN 16931: no rule of XRechnung
    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                                       invoice = ls_invoice
                                                       profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    cl_abap_unit_assert=>assert_initial( lt_finding ).

    " the profile given wins over BT-24
    lt_finding = zabapdoc_cl_adoc_einv=>validate(
                     xml     = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                              profile = zabapdoc_cl_adoc_einv=>profiles-en16931 )
                     profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
    READ TABLE lt_finding WITH KEY rule = `BR-DE-15` TRANSPORTING NO FIELDS.
    temp5 = sy-subrc.
    temp3 = boolc( temp5 = 0 ).
    cl_abap_unit_assert=>assert_true( temp3 ).

  ENDMETHOD.

  METHOD validate_decimals.

    DATA lv_xml TYPE string.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    FIELD-SYMBOLS <temp53> LIKE LINE OF lt_finding.
    DATA temp54 LIKE sy-tabix.
    lv_xml = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                       zabapdoc_cl_adoc_einv=>write( invoice = xrechnung_invoice( )
                                                      profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
    lv_xml = replace( val  = lv_xml
                      sub  = `<ram:DuePayableAmount>1428.00</ram:DuePayableAmount>`
                      with = `<ram:DuePayableAmount>1428.001</ram:DuePayableAmount>` ).

    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_finding ) ).
    temp54 = sy-tabix.
    READ TABLE lt_finding INDEX 1 ASSIGNING <temp53>.
    sy-tabix = temp54.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `BR-DEC-18`
                                        act = <temp53>-rule ).

  ENDMETHOD.

  METHOD validate_zugferd_subsets.

    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp4 TYPE xsdboolean.
    DATA temp9 LIKE sy-subrc.
    DATA temp5 TYPE xsdboolean.
    DATA temp10 LIKE sy-subrc.
    DATA lv_xml TYPE xstring.
    DATA temp6 TYPE xsdboolean.
    DATA temp11 LIKE sy-subrc.
    DATA temp7 TYPE xsdboolean.
    DATA temp12 LIKE sy-subrc.
    DATA temp8 TYPE xsdboolean.
    DATA temp13 LIKE sy-subrc.
    ls_invoice = xrechnung_invoice( ).

    " MINIMUM: no lines - each a warning, once; no rule of EN 16931
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                                 profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    READ TABLE lt_finding WITH KEY severity = zabapdoc_cl_adoc_einv=>severity-error TRANSPORTING NO FIELDS.
    temp9 = sy-subrc.
    temp4 = boolc( temp9 = 0 ).
    cl_abap_unit_assert=>assert_false( temp4 ).
    READ TABLE lt_finding WITH KEY rule = `NOT-IN-PROFILE` text = `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem has no place in the profile MINIMUM, it is left out` TRANSPORTING NO FIELDS.
    temp10 = sy-subrc.
    temp5 = boolc( temp10 = 0 ).
    cl_abap_unit_assert=>assert_true( temp5 ).

    " the file read: BT-24 names the profile, the rules of EN 16931 are not checked - BR-16 would ask for a line
    lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate( xml     = lv_xml
                                                   profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
    READ TABLE lt_finding WITH KEY rule = `BR-16` TRANSPORTING NO FIELDS.
    temp11 = sy-subrc.
    temp6 = boolc( temp11 = 0 ).
    cl_abap_unit_assert=>assert_true( temp6 ).

    " BASIC WL: no lines either; BASIC: the rules of EN 16931
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                           profile = zabapdoc_cl_adoc_einv=>profiles-basic_wl ).
    READ TABLE lt_finding WITH KEY rule = `NOT-IN-PROFILE` TRANSPORTING NO FIELDS.
    temp12 = sy-subrc.
    temp7 = boolc( temp12 = 0 ).
    cl_abap_unit_assert=>assert_true( temp7 ).
    CLEAR ls_invoice-currency.
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                           profile = zabapdoc_cl_adoc_einv=>profiles-basic ).
    READ TABLE lt_finding WITH KEY rule = `BR-05` TRANSPORTING NO FIELDS.
    temp13 = sy-subrc.
    temp8 = boolc( temp13 = 0 ).
    cl_abap_unit_assert=>assert_true( temp8 ).

  ENDMETHOD.

  METHOD validate_extended.

    " EXTENDED: the rules of EN 16931, nothing left out; BT-24 of the file names the profile
    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA lv_xml TYPE xstring.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp9 TYPE xsdboolean.
    DATA temp14 LIKE sy-subrc.
    DATA temp10 TYPE xsdboolean.
    DATA temp15 LIKE sy-subrc.
    ls_invoice = xrechnung_invoice( ).
    lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-extended ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_cii=>guideline-extended
                                        act = zabapdoc_cl_adoc_einv=>read( lv_xml )-specification_id ).
    CLEAR ls_invoice-currency.
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                                 profile = zabapdoc_cl_adoc_einv=>profiles-extended ).
    READ TABLE lt_finding WITH KEY rule = `BR-05` TRANSPORTING NO FIELDS.
    temp14 = sy-subrc.
    temp9 = boolc( temp14 = 0 ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    READ TABLE lt_finding WITH KEY rule = `NOT-IN-PROFILE` TRANSPORTING NO FIELDS.
    temp15 = sy-subrc.
    temp10 = boolc( temp15 = 0 ).
    cl_abap_unit_assert=>assert_false( temp10 ).

  ENDMETHOD.

  METHOD readme_example.

    " the example of README.md, as it is there
    DATA temp55 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp44 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp45 LIKE LINE OF temp44.
    DATA temp35 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp36 LIKE LINE OF temp35.
    DATA ls_invoice LIKE temp55.
    DATA lv_xml TYPE xstring.
    DATA temp56 TYPE zabapdoc_cl_adoc_einv=>ty_s_totals.
    DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    CLEAR temp55.
    temp55-number = `RE-2027-0001`.
    temp55-issue_date = `20270115`.
    temp55-type_code = zabapdoc_cl_adoc_einv=>type_codes-invoice.
    temp55-currency = `EUR`.
    temp55-due_date = `20270214`.
    temp55-buyer_reference = `04011000-12345-34`.
    CLEAR temp55-seller.
    temp55-seller-name = `ACME GmbH`.
    temp55-seller-vat_id = `DE123456789`.
    CLEAR temp55-seller-electronic_address.
    temp55-seller-electronic_address-id = `invoice@acme.example`.
    temp55-seller-electronic_address-scheme = `EM`.
    CLEAR temp55-seller-address.
    temp55-seller-address-line1 = `Example Street 1`.
    temp55-seller-address-city = `Berlin`.
    temp55-seller-address-post_code = `10115`.
    temp55-seller-address-country = `DE`.
    CLEAR temp55-seller-contact.
    temp55-seller-contact-name = `Accounts receivable`.
    temp55-seller-contact-phone = `+49 30 1234567`.
    temp55-seller-contact-email = `ar@acme.example`.
    CLEAR temp55-buyer.
    temp55-buyer-name = `Example AG`.
    CLEAR temp55-buyer-electronic_address.
    temp55-buyer-electronic_address-id = `invoices@example.example`.
    temp55-buyer-electronic_address-scheme = `EM`.
    CLEAR temp55-buyer-address.
    temp55-buyer-address-line1 = `Sample Road 2`.
    temp55-buyer-address-city = `Hamburg`.
    temp55-buyer-address-post_code = `20095`.
    temp55-buyer-address-country = `DE`.
    CLEAR temp55-delivery.
    temp55-delivery-date = `20270110`.
    CLEAR temp55-payment.
    temp55-payment-means_code = `58`.
    CLEAR temp44.
    temp45-id = `DE91100000000123456789`.
    INSERT temp45 INTO TABLE temp44.
    temp55-payment-t_account = temp44.
    temp55-payment-terms = `Payable within 30 days net`.
    CLEAR temp35.
    temp36-id = `1`.
    temp36-name = `Pump`.
    temp36-quantity = 12.
    temp36-unit = `C62`.
    temp36-net_price = `100.00`.
    temp36-vat_category = `S`.
    temp36-vat_rate = 19.
    INSERT temp36 INTO TABLE temp35.
    temp55-t_line = temp35.
    ls_invoice = temp55.

    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ).

    lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                  syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).

    " what README says of it: the amounts, no finding, the same invoice read back
    CLEAR temp56.
    temp56-line_total = `1200.00`.
    temp56-net_total = `1200.00`.
    temp56-vat_total = `228.00`.
    temp56-gross_total = `1428.00`.
    temp56-due = `1428.00`.
    cl_abap_unit_assert=>assert_equals( exp = temp56
                                        act = ls_invoice-totals ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate_invoice(
                                             invoice = ls_invoice
                                             profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
    ls_read = zabapdoc_cl_adoc_einv=>read( lv_xml ).
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-t_line
                                        act = ls_read-t_line ).

  ENDMETHOD.

  METHOD validate_invoice_profiles.

    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    FIELD-SYMBOLS <temp57> LIKE LINE OF ls_invoice-t_line.
    DATA temp58 LIKE sy-tabix.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp11 TYPE xsdboolean.
    DATA temp16 LIKE sy-subrc.
    DATA temp17 LIKE sy-subrc.
    DATA temp18 LIKE sy-tabix.
    FIELD-SYMBOLS <temp59> LIKE LINE OF lt_finding.
    DATA temp60 LIKE sy-tabix.
    FIELD-SYMBOLS <temp61> LIKE LINE OF lt_finding.
    DATA temp62 LIKE sy-tabix.
    ls_invoice = xrechnung_invoice( ).
    temp58 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp57>.
    sy-tabix = temp58.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp57>-unit = `PIECE`.

    " an empty BT-24 is the profile's
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                                 profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
    temp17 = sy-subrc.
    temp18 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-01` TRANSPORTING NO FIELDS.
    temp16 = sy-subrc.
    sy-subrc = temp17.
    sy-tabix = temp18.
    temp11 = boolc( temp16 = 0 ).
    cl_abap_unit_assert=>assert_false( temp11 ).
    " BR-CL-23 an error in EN 16931, a warning in XRechnung
    temp60 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-CL-23` ASSIGNING <temp59>.
    sy-tabix = temp60.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                        act = <temp59>-severity ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                           profile = `xrechnung` ).
    temp62 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-CL-23` ASSIGNING <temp61>.
    sy-tabix = temp62.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = <temp61>-severity ).

    TRY.
        zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                  profile = `NONE` ).
        cl_abap_unit_assert=>fail( `an unknown profile raises` ).
      CATCH zabapdoc_cx_adoc_einv_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_compare DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS compare FOR TESTING.
ENDCLASS.
CLASS ltcl_compare IMPLEMENTATION.
  METHOD compare.
    DATA ref TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA doc LIKE ref.
    FIELD-SYMBOLS <temp63> LIKE LINE OF doc-t_line.
    DATA temp64 LIKE sy-tabix.
    FIELD-SYMBOLS <temp65> LIKE LINE OF doc-t_line.
    DATA temp66 LIKE sy-tabix.
    FIELD-SYMBOLS <temp67> LIKE LINE OF doc-t_line.
    DATA temp68 LIKE sy-tabix.
    DATA duplicate TYPE zabapdoc_cl_adoc_einv=>ty_s_line.
    FIELD-SYMBOLS <temp37> LIKE LINE OF doc-t_line.
    DATA temp38 LIKE sy-tabix.
    DATA temp69 TYPE zabapdoc_cl_adoc_einv=>ty_s_line.
    DATA diff TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    FIELD-SYMBOLS <temp70> LIKE LINE OF diff.
    DATA temp71 LIKE sy-tabix.
    ref = zabapdoc_cl_adoc_einv_demo=>invoice( ).
    doc = ref.
    SORT doc-t_line BY id DESCENDING.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>compare( expected = ref actual = doc ) ).
    temp64 = sy-tabix.
    READ TABLE doc-t_line INDEX 1 ASSIGNING <temp63>.
    sy-tabix = temp64.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp63>-quantity = 777.
    temp66 = sy-tabix.
    READ TABLE doc-t_line INDEX 1 ASSIGNING <temp65>.
    sy-tabix = temp66.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp65>-net_price = 12.
    temp68 = sy-tabix.
    READ TABLE doc-t_line INDEX 1 ASSIGNING <temp67>.
    sy-tabix = temp68.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp67>-vat_rate = 23.
    DELETE doc-t_line INDEX 2.
    temp38 = sy-tabix.
    READ TABLE doc-t_line INDEX 1 ASSIGNING <temp37>.
    sy-tabix = temp38.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    duplicate = <temp37>.
    INSERT duplicate INTO TABLE doc-t_line.
    CLEAR temp69.
    temp69-id = `unknown`.
    INSERT temp69 INTO TABLE doc-t_line.
    doc-currency = `USD`.
    doc-totals-due = 12.
    diff = zabapdoc_cl_adoc_einv=>compare( expected = ref actual = doc language = `DE` ).
    cl_abap_unit_assert=>assert_equals( act = lines( diff ) exp = 8 ).
    temp71 = sy-tabix.
    READ TABLE diff WITH KEY rule = `MISSING` ASSIGNING <temp70>.
    sy-tabix = temp71.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( act = <temp70>-text exp = `Position fehlt` ).
  ENDMETHOD.
ENDCLASS.
