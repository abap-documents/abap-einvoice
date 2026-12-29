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
    METHODS calculate_rounds_once      FOR TESTING.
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
    METHODS validate_values_on_own_lines FOR TESTING.
    METHODS validate_blank_name        FOR TESTING.
    METHODS validate_blank_behind_amount FOR TESTING.
    METHODS validate_impossible_date   FOR TESTING.
    METHODS validate_no_number         FOR TESTING.
    METHODS validate_missing_numbers   FOR TESTING.
    METHODS validate_missing_in_minimum FOR TESTING.
    METHODS validate_type_code_of_root FOR TESTING.
    METHODS validate_vatex_lower_case  FOR TESTING.
    METHODS validate_same_tax_currency FOR TESTING.
    METHODS write_document_types       FOR TESTING.
    METHODS validate_no_specification FOR TESTING.
    METHODS validate_card_number FOR TESTING.
    METHODS validate_invoice_profiles  FOR TESTING.
    METHODS validate_zugferd_subsets   FOR TESTING.
    METHODS validate_rounding_in_basic FOR TESTING.
    METHODS validate_no_vat_scheme     FOR TESTING.
    METHODS validate_amount_currency   FOR TESTING.
    METHODS validate_empty_period      FOR TESTING.
    METHODS validate_date_format       FOR TESTING.
    METHODS validate_second_means      FOR TESTING.
    METHODS validate_credit_due_date   FOR TESTING.
    METHODS validate_extended          FOR TESTING.
    METHODS readme_example             FOR TESTING.

    "! An invoice XRechnung accepts
    CLASS-METHODS xrechnung_invoice
      RETURNING
        VALUE(result) TYPE ty_s_invoice_alias.

    "! The rules, each with its severity, validate( ) finds in the XML of the invoice after a
    "! text was replaced: `BR-01:ERROR BR-02:WARNING`; fails when the text is not there
    CLASS-METHODS rules_after
      IMPORTING
        invoice       TYPE ty_s_invoice_alias
        syntax        TYPE string
        profile       TYPE string DEFAULT `EN 16931`
        sub           TYPE string
        with          TYPE string
        occ           TYPE i DEFAULT 1
      RETURNING
        VALUE(result) TYPE string.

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

  METHOD validate_values_on_own_lines.

    " a valid invoice with every code, identifier, quantity, rate, date and indicator on a
    " line of its own stays valid: the reference validators accept it, the rules of EN 16931
    " compare with normalize-space( ) - for an amount see validate_blank_behind_amount( ).
    " The line feed behind the discount line of the
    " payment terms (BR-DE-18) is part of the text and stays
    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
      DATA temp55 TYPE string.
      DATA lv_xml TYPE string.
    ls_invoice = xrechnung_invoice( ).
    ls_invoice-payment-terms = |#SKONTO#TAGE=14#PROZENT=2.00#\n|.
    DO 2 TIMES.
      IF sy-index = 1.
        temp55 = `CII`.
      ELSE.
        temp55 = `UBL`.
      ENDIF.
      lv_xml = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                         zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                       syntax  = temp55
                                                       profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
      lv_xml = replace( val   = lv_xml
                        regex = `(<[a-z]+:[A-Za-z]*(Code|ID|Quantity|Percent|Numeric|Date|DateTimeString|Indicator)( [^>]*)?>)([^<>]+)</`
                        with  = |$1\n      $4\n    </|
                        occ   = 0 ).

      cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ) ).
    ENDDO.

  ENDMETHOD.

  METHOD validate_blank_name.

    " BR-06: an invoice shall contain the seller name (BT-27) - the rule of EN 16931
    " tests normalize-space( ) of it, so a name of white space only breaks it
    DATA lv_xml TYPE string.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp4 TYPE xsdboolean.
    DATA temp6 LIKE sy-subrc.
    lv_xml = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                       zabapdoc_cl_adoc_einv=>write( invoice = xrechnung_invoice( )
                                                     profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
    lv_xml = replace( val  = lv_xml
                      sub  = `<ram:Name>ACME GmbH</ram:Name>`
                      with = |<ram:Name> \n </ram:Name>| ).

    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

    READ TABLE lt_finding WITH KEY rule = `BR-06` TRANSPORTING NO FIELDS.
    temp6 = sy-subrc.
    temp4 = boolc( temp6 = 0 ).
    cl_abap_unit_assert=>assert_true( temp4 ).

  ENDMETHOD.

  METHOD rules_after.

    DATA lv_xml TYPE string.
    DATA temp5 TYPE xsdboolean.
    DATA temp56 TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA ls_finding LIKE LINE OF temp56.
      DATA temp57 TYPE string.
    lv_xml = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                       zabapdoc_cl_adoc_einv=>write( invoice = invoice
                                                     syntax  = syntax
                                                     profile = profile ) ).
    temp5 = boolc( lv_xml CS sub ).
    cl_abap_unit_assert=>assert_true( act = temp5
                                      msg = |{ syntax }: { sub }| ).
    lv_xml = replace( val  = lv_xml
                      sub  = sub
                      with = with
                      occ  = occ ).
    temp56 = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).
    LOOP AT temp56
         INTO ls_finding.
      IF result IS NOT INITIAL.
        temp57 = ` `.
      ELSE.
        CLEAR temp57.
      ENDIF.
      result = |{ result }{ temp57 }{ ls_finding-rule }:{ ls_finding-severity }|.
    ENDLOOP.

  ENDMETHOD.

  METHOD validate_blank_behind_amount.

    " BR-DEC-18 counts the characters behind the point, white space too: the reference
    " validators reject the amount, though it has 2 decimals - and it is read
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-DEC-18:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `CII`
                           sub = `<ram:DuePayableAmount>1428.00<` with = `<ram:DuePayableAmount>1428.00 <` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-DEC-18:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `UBL`
                           sub = `<cbc:PayableAmount currencyID="EUR">1428.00<`
                           with = |<cbc:PayableAmount currencyID="EUR">\n1428.00\n<| ) ).
    " BR-DEC-13 of CII compares the value of the VAT total
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `CII`
                           sub = `<ram:TaxTotalAmount currencyID="EUR">228.00<`
                           with = `<ram:TaxTotalAmount currencyID="EUR">228.00 <` ) ).
    " in front of the number, or behind one decimal, it does not count
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `CII`
                           sub = `<ram:DuePayableAmount>1428.00<` with = `<ram:DuePayableAmount>  1428.0 <` ) ).

  ENDMETHOD.

  METHOD validate_impossible_date.

    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    ls_invoice = xrechnung_invoice( ).
    " no month 13: CII-DT-097 of the reference validators, in UBL the XML schema (xs:date)
    cl_abap_unit_assert=>assert_equals(
        exp = `CII-DT-097:ERROR`
        act = rules_after( invoice = ls_invoice syntax = `CII` sub = `20270214` with = `20271301` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `XML-SCHEMA:ERROR`
        act = rules_after( invoice = ls_invoice syntax = `UBL` sub = `2027-02-14` with = `2027-13-01` ) ).
    " an issue date that is none is no issue date
    cl_abap_unit_assert=>assert_equals(
        exp = `XML-SCHEMA:ERROR BR-03:ERROR`
        act = rules_after( invoice = ls_invoice syntax = `UBL` sub = `2027-01-15` with = `2027-00-15` ) ).
    " no 30 February: the pattern of CII-DT-097 lets it pass, the schema of UBL does not
    cl_abap_unit_assert=>assert_equals(
        exp = `CII-DT-097:WARNING`
        act = rules_after( invoice = ls_invoice syntax = `CII` sub = `20270214` with = `20270230` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `XML-SCHEMA:ERROR`
        act = rules_after( invoice = ls_invoice syntax = `UBL` sub = `2027-02-14` with = `2027-02-29` ) ).
    " the leap day
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = rules_after( invoice = ls_invoice syntax = `UBL` sub = `2027-02-14` with = `2028-02-29` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = rules_after( invoice = ls_invoice syntax = `CII` sub = `20270214` with = `20280229` ) ).

  ENDMETHOD.

  METHOD validate_no_number.

    " a text where the schemas ask for a number
    cl_abap_unit_assert=>assert_equals(
        exp = `XML-SCHEMA:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `CII`
                           sub  = `<ram:BilledQuantity unitCode="C62">12<`
                           with = `<ram:BilledQuantity unitCode="C62">twelve<` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `XML-SCHEMA:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `UBL`
                           sub  = `<cbc:InvoicedQuantity unitCode="C62">12<`
                           with = `<cbc:InvoicedQuantity unitCode="C62"><` ) ).

  ENDMETHOD.

  METHOD validate_missing_numbers.

    TYPES: BEGIN OF ty_s_case,
             syntax TYPE string,
             sub    TYPE string,
             rule   TYPE string,
           END OF ty_s_case.
    TYPES temp2 TYPE STANDARD TABLE OF ty_s_case WITH DEFAULT KEY.
DATA lt_case TYPE temp2.

    " every number EN 16931 asks for, left out of the XML
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp58> LIKE LINE OF ls_invoice-t_line.
    DATA temp59 LIKE sy-tabix.
    FIELD-SYMBOLS <temp60> LIKE LINE OF ls_invoice-t_line.
    DATA temp61 LIKE sy-tabix.
    FIELD-SYMBOLS <temp62> LIKE LINE OF ls_invoice-t_line.
    DATA temp63 LIKE sy-tabix.
    FIELD-SYMBOLS <temp64> LIKE LINE OF ls_invoice-t_line.
    DATA temp65 LIKE sy-tabix.
    DATA temp35 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp36 LIKE LINE OF temp35.
    DATA temp66 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp67 LIKE LINE OF temp66.
    DATA temp68 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp69 LIKE LINE OF temp68.
    DATA temp70 LIKE lt_case.
    DATA temp71 LIKE LINE OF temp70.
    DATA ls_case LIKE LINE OF lt_case.
      DATA lv_rules TYPE string.
      DATA temp6 TYPE xsdboolean.
    ls_invoice = full_invoice( ).
    CLEAR ls_invoice-tax_currency.
    temp59 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp58>.
    sy-tabix = temp59.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp58>-net_amount = `901.01`.
    temp61 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp60>.
    sy-tabix = temp61.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp60>-net_price = `902`.
    temp63 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp62>.
    sy-tabix = temp63.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp62>-quantity = 903.
    temp65 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp64>.
    sy-tabix = temp65.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR temp35.
    temp36-charge = abap_false.
    temp36-amount = `904.01`.
    temp36-reason = `a`.
    INSERT temp36 INTO TABLE temp35.
    temp36-charge = abap_true.
    temp36-amount = `905.01`.
    temp36-reason = `b`.
    INSERT temp36 INTO TABLE temp35.
    <temp64>-t_allowance_charge = temp35.
    CLEAR temp66.
    temp67-charge = abap_false.
    temp67-amount = `906.01`.
    temp67-reason = `c`.
    temp67-vat_category = `S`.
    temp67-vat_rate = 19.
    INSERT temp67 INTO TABLE temp66.
    temp67-charge = abap_true.
    temp67-amount = `907.01`.
    temp67-reason = `d`.
    temp67-vat_category = `S`.
    temp67-vat_rate = 19.
    INSERT temp67 INTO TABLE temp66.
    ls_invoice-t_allowance_charge = temp66.
    CLEAR temp68.
    temp69-taxable_amount = `908.01`.
    temp69-tax_amount = `909.01`.
    temp69-category = `S`.
    temp69-rate = `91.5`.
    INSERT temp69 INTO TABLE temp68.
    ls_invoice-t_vat = temp68.
    CLEAR ls_invoice-totals.
    ls_invoice-totals-line_total = `910.01`.
    ls_invoice-totals-net_total = `911.01`.
    ls_invoice-totals-gross_total = `912.01`.
    ls_invoice-totals-due = `913.01`.
    CLEAR temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-12`.
    temp71-sub = `<ram:LineTotalAmount>910.01</ram:LineTotalAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-13`.
    temp71-sub = `<ram:TaxBasisTotalAmount>911.01</ram:TaxBasisTotalAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-14`.
    temp71-sub = `<ram:GrandTotalAmount>912.01</ram:GrandTotalAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-15`.
    temp71-sub = `<ram:DuePayableAmount>913.01</ram:DuePayableAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-22`.
    temp71-sub = `<ram:BilledQuantity unitCode="C62">903</ram:BilledQuantity>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-24`.
    temp71-sub = `<ram:LineTotalAmount>901.01</ram:LineTotalAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-26`.
    temp71-sub = `<ram:ChargeAmount>902</ram:ChargeAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-31`.
    temp71-sub = `<ram:ActualAmount>906.01</ram:ActualAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-36`.
    temp71-sub = `<ram:ActualAmount>907.01</ram:ActualAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-41`.
    temp71-sub = `<ram:ActualAmount>904.01</ram:ActualAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-43`.
    temp71-sub = `<ram:ActualAmount>905.01</ram:ActualAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-45`.
    temp71-sub = `<ram:BasisAmount>908.01</ram:BasisAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-46`.
    temp71-sub = `<ram:CalculatedAmount>909.01</ram:CalculatedAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-rule = `BR-48`.
    temp71-sub = `<ram:RateApplicablePercent>91.5</ram:RateApplicablePercent>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-12`.
    temp71-sub = `<cbc:LineExtensionAmount currencyID="EUR">910.01</cbc:LineExtensionAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-13`.
    temp71-sub = `<cbc:TaxExclusiveAmount currencyID="EUR">911.01</cbc:TaxExclusiveAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-14`.
    temp71-sub = `<cbc:TaxInclusiveAmount currencyID="EUR">912.01</cbc:TaxInclusiveAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-15`.
    temp71-sub = `<cbc:PayableAmount currencyID="EUR">913.01</cbc:PayableAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-22`.
    temp71-sub = `<cbc:InvoicedQuantity unitCode="C62">903</cbc:InvoicedQuantity>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-24`.
    temp71-sub = `<cbc:LineExtensionAmount currencyID="EUR">901.01</cbc:LineExtensionAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-26`.
    temp71-sub = `<cbc:PriceAmount currencyID="EUR">902</cbc:PriceAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-31`.
    temp71-sub = `<cbc:Amount currencyID="EUR">906.01</cbc:Amount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-36`.
    temp71-sub = `<cbc:Amount currencyID="EUR">907.01</cbc:Amount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-41`.
    temp71-sub = `<cbc:Amount currencyID="EUR">904.01</cbc:Amount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-43`.
    temp71-sub = `<cbc:Amount currencyID="EUR">905.01</cbc:Amount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-45`.
    temp71-sub = `<cbc:TaxableAmount currencyID="EUR">908.01</cbc:TaxableAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-46`.
    temp71-sub = `<cbc:TaxAmount currencyID="EUR">909.01</cbc:TaxAmount>`.
    INSERT temp71 INTO TABLE temp70.
    CLEAR temp71.
    temp71-syntax = `CII`.
    temp71-syntax = `UBL`.
    temp71-rule = `BR-48`.
    temp71-sub = `<cbc:Percent>91.5</cbc:Percent>`.
    INSERT temp71 INTO TABLE temp70.
    lt_case = temp70.

    LOOP AT lt_case INTO ls_case.
      lv_rules = rules_after( invoice = ls_invoice
                                    syntax  = ls_case-syntax
                                    sub     = ls_case-sub
                                    with    = `` ).
      temp6 = boolc( lv_rules CS |{ ls_case-rule }:ERROR| ).
      cl_abap_unit_assert=>assert_true( act = temp6
                                        msg = |{ ls_case-syntax } { ls_case-rule }: { lv_rules }| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD validate_missing_in_minimum.

    " MINIMUM has no place for the sum of the lines, and its own rules are not checked
    cl_abap_unit_assert=>assert_initial( rules_after( invoice = xrechnung_invoice( )
                                                      syntax  = `CII`
                                                      profile = zabapdoc_cl_adoc_einv=>profiles-minimum
                                                      sub     = `<ram:TypeCode>380<`
                                                      with    = `<ram:TypeCode>381<` ) ).

  ENDMETHOD.

  METHOD validate_type_code_of_root.

    DATA ls_credit TYPE ltcl_einv=>ty_s_invoice_alias.
    ls_credit = xrechnung_invoice( ).
    ls_credit-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    " UBL: the codes of a credit note in a CreditNote, the others in an Invoice; 81 in both
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-CL-01:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `UBL` sub = `InvoiceTypeCode>380` with = `InvoiceTypeCode>381` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-CL-01:ERROR`
        act = rules_after( invoice = ls_credit syntax = `UBL` sub = `CreditNoteTypeCode>381` with = `CreditNoteTypeCode>380` ) ).
    cl_abap_unit_assert=>assert_initial(
        rules_after( invoice = xrechnung_invoice( ) syntax = `UBL` sub = `InvoiceTypeCode>380` with = `InvoiceTypeCode>81` ) ).
    cl_abap_unit_assert=>assert_initial(
        rules_after( invoice = ls_credit syntax = `UBL` sub = `CreditNoteTypeCode>381` with = `CreditNoteTypeCode>81` ) ).
    " a code of no list: once
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-CL-01:ERROR`
        act = rules_after( invoice = ls_credit syntax = `UBL` sub = `CreditNoteTypeCode>381` with = `CreditNoteTypeCode>999` ) ).
    " CII has one root for both
    cl_abap_unit_assert=>assert_initial(
        rules_after( invoice = xrechnung_invoice( ) syntax = `CII` sub = `<ram:TypeCode>380<` with = `<ram:TypeCode>381<` ) ).

  ENDMETHOD.

  METHOD validate_vatex_lower_case.

    " BR-CL-22 compares the code of the exemption reason in upper case
    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    FIELD-SYMBOLS <temp72> LIKE LINE OF ls_invoice-t_line.
    DATA temp73 LIKE sy-tabix.
    FIELD-SYMBOLS <temp74> LIKE LINE OF ls_invoice-t_line.
    DATA temp75 LIKE sy-tabix.
    DATA temp76 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp77 LIKE LINE OF temp76.
    ls_invoice = xrechnung_invoice( ).
    temp73 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp72>.
    sy-tabix = temp73.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp72>-vat_category = `E`.
    temp75 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp74>.
    sy-tabix = temp75.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp74>-vat_rate = 0.
    CLEAR temp76.
    temp77-category = `E`.
    temp77-exemption_code = `vatex-eu-132`.
    INSERT temp77 INTO TABLE temp76.
    ls_invoice-t_vat = temp76.
    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate_invoice(
                                             invoice = ls_invoice
                                             profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).

  ENDMETHOD.

  METHOD validate_same_tax_currency.

    " BR-53: in UBL the VAT total in the currency of the invoice is that in the same VAT
    " accounting currency too; the rule of CII wants the two currencies to differ
    cl_abap_unit_assert=>assert_initial(
        rules_after( invoice = xrechnung_invoice( ) syntax = `UBL`
                     sub  = `</cbc:DocumentCurrencyCode>`
                     with = `</cbc:DocumentCurrencyCode><cbc:TaxCurrencyCode>EUR</cbc:TaxCurrencyCode>` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-53:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `UBL`
                           sub  = `</cbc:DocumentCurrencyCode>`
                           with = `</cbc:DocumentCurrencyCode><cbc:TaxCurrencyCode>USD</cbc:TaxCurrencyCode>` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-53:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `CII`
                           sub  = `<ram:InvoiceCurrencyCode>`
                           with = `<ram:TaxCurrencyCode>EUR</ram:TaxCurrencyCode><ram:InvoiceCurrencyCode>` ) ).
    " XRechnung takes over the rule of Peppol that they differ
    cl_abap_unit_assert=>assert_equals(
        exp = `PEPPOL-EN16931-R005:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `UBL` profile = `XRECHNUNG`
                           sub  = `</cbc:DocumentCurrencyCode>`
                           with = `</cbc:DocumentCurrencyCode><cbc:TaxCurrencyCode>EUR</cbc:TaxCurrencyCode>` ) ).

  ENDMETHOD.

  METHOD write_document_types.

    " a corrected and a self-billed invoice: an Invoice in UBL, read back as written
    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA temp78 TYPE zabapdoc_cl_adoc_einv=>ty_t_preceding.
    DATA temp79 LIKE LINE OF temp78.
    DATA temp37 TYPE string_table.
    DATA temp80 LIKE temp37.
        DATA temp81 TYPE string.
        DATA lv_xml TYPE xstring.
      DATA temp7 TYPE xsdboolean.
    ls_invoice = xrechnung_invoice( ).
    CLEAR temp78.
    temp79-number = `RE-2027-0000`.
    temp79-issue_date = `20270110`.
    INSERT temp79 INTO TABLE temp78.
    ls_invoice-t_preceding = temp78.
    CLEAR temp37.
    INSERT zabapdoc_cl_adoc_einv=>type_codes-corrected INTO TABLE temp37.
    INSERT zabapdoc_cl_adoc_einv=>type_codes-self_billed INTO TABLE temp37.
    temp80 = temp37.
    LOOP AT temp80 INTO ls_invoice-type_code.
      DO 2 TIMES.
        IF sy-index = 1.
          temp81 = `CII`.
        ELSE.
          temp81 = `UBL`.
        ENDIF.
        lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                     syntax  = temp81
                                                     profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
        cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
        cl_abap_unit_assert=>assert_equals( exp = ls_invoice-type_code
                                            act = zabapdoc_cl_adoc_einv=>read( lv_xml )-type_code ).
      ENDDO.
      temp7 = boolc( zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring( lv_xml )
CS |<cbc:InvoiceTypeCode>{ ls_invoice-type_code }<| ).
      cl_abap_unit_assert=>assert_true( temp7 ).
    ENDLOOP.

  ENDMETHOD.

  METHOD calculate_rounds_once.

    " 0.000001 x 4999.999999 = 0.004999999999, 0.099999 x 0.100001 / 2 = 0.0049999999995:
    " below half a cent, so nothing - rounded to 10 decimals first it would be half a cent
    DATA temp82 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp39 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp40 LIKE LINE OF temp39.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp83> LIKE LINE OF ls_invoice-t_line.
    DATA temp84 LIKE sy-tabix.
    FIELD-SYMBOLS <temp85> LIKE LINE OF ls_invoice-t_line.
    DATA temp86 LIKE sy-tabix.
    FIELD-SYMBOLS <temp87> LIKE LINE OF ls_invoice-t_line.
    DATA temp88 LIKE sy-tabix.
    CLEAR temp82.
    CLEAR temp39.
    CLEAR temp40.
    temp40-vat_category = `S`.
    temp40-vat_rate = 19.
    temp40-id = `1`.
    temp40-quantity = `0.000001`.
    temp40-net_price = `4999.999999`.
    INSERT temp40 INTO TABLE temp39.
    CLEAR temp40.
    temp40-vat_category = `S`.
    temp40-vat_rate = 19.
    temp40-id = `2`.
    temp40-quantity = `0.099999`.
    temp40-net_price = `0.100001`.
    temp40-price_base_quantity = 2.
    INSERT temp40 INTO TABLE temp39.
    CLEAR temp40.
    temp40-vat_category = `S`.
    temp40-vat_rate = 19.
    temp40-id = `3`.
    temp40-quantity = `0.000001`.
    temp40-net_price = `5000`.
    INSERT temp40 INTO TABLE temp39.
    temp82-t_line = temp39.
    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( temp82 ).
    temp84 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp83>.
    sy-tabix = temp84.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0.00`
                                        act = <temp83>-net_amount ).
    temp86 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 2 ASSIGNING <temp85>.
    sy-tabix = temp86.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0.00`
                                        act = <temp85>-net_amount ).
    temp88 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 3 ASSIGNING <temp87>.
    sy-tabix = temp88.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0.01`
                                        act = <temp87>-net_amount ).

  ENDMETHOD.

  METHOD validate_no_specification.
      DATA temp89 TYPE string.
      DATA lv_xml TYPE string.
      DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
      DATA temp8 TYPE xsdboolean.
      DATA temp7 LIKE sy-subrc.

    " BR-01: a file without BT-24 breaks it - validate_invoice( ) fills an empty one, for
    " data not written yet, validate( ) must not
    DO 2 TIMES.
      IF sy-index = 1.
        temp89 = `CII`.
      ELSE.
        temp89 = `UBL`.
      ENDIF.
      lv_xml = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                         zabapdoc_cl_adoc_einv=>write( invoice = xrechnung_invoice( )
                                                       syntax  = temp89
                                                       profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
      lv_xml = replace( val  = lv_xml
                        sub  = zabapdoc_cl_adoc_einv_cii=>guideline_id( zabapdoc_cl_adoc_einv=>profiles-xrechnung )
                        with = `` ).

      lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

      READ TABLE lt_finding WITH KEY rule = `BR-01` TRANSPORTING NO FIELDS.
      temp7 = sy-subrc.
      temp8 = boolc( temp7 = 0 ).
      cl_abap_unit_assert=>assert_true( temp8 ).
    ENDDO.

  ENDMETHOD.

  METHOD validate_card_number.

    " BR-51: a card number of more than 10 characters - the reference validators reject it
    " in CII (error) and warn in UBL. 6 + 4 digits are fine in both
    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    FIELD-SYMBOLS <temp90> LIKE LINE OF lt_finding.
    DATA temp91 LIKE sy-tabix.
    FIELD-SYMBOLS <temp92> LIKE LINE OF lt_finding.
    DATA temp93 LIKE sy-tabix.
    ls_invoice = xrechnung_invoice( ).
    CLEAR ls_invoice-payment.
    ls_invoice-payment-means_code = `54`.
    ls_invoice-payment-terms = `Paid`.
    CLEAR ls_invoice-payment-card.
    ls_invoice-payment-card-number = `4111111111111111`.
    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                                             invoice = ls_invoice
                                                             profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    temp91 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-51` ASSIGNING <temp90>.
    sy-tabix = temp91.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                        act = <temp90>-severity ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                                       invoice = ls_invoice
                                                       syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                                       profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    temp93 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-51` ASSIGNING <temp92>.
    sy-tabix = temp93.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = <temp92>-severity ).

    ls_invoice-payment-card-number = `4111111111`.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                                                               invoice = ls_invoice
                                                                               profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ) ).

  ENDMETHOD.

  METHOD validate_zugferd_subsets.

    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp9 TYPE xsdboolean.
    DATA temp8 LIKE sy-subrc.
    DATA temp10 TYPE xsdboolean.
    DATA temp14 LIKE sy-subrc.
    DATA lv_xml TYPE xstring.
    DATA temp11 TYPE xsdboolean.
    DATA temp15 LIKE sy-subrc.
    DATA temp12 TYPE xsdboolean.
    DATA temp16 LIKE sy-subrc.
    DATA temp13 TYPE xsdboolean.
    DATA temp17 LIKE sy-subrc.
    ls_invoice = xrechnung_invoice( ).

    " MINIMUM: no lines - each a warning, once; no rule of EN 16931
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                                profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    READ TABLE lt_finding WITH KEY severity = zabapdoc_cl_adoc_einv=>severity-error TRANSPORTING NO FIELDS.
    temp8 = sy-subrc.
    temp9 = boolc( temp8 = 0 ).
    cl_abap_unit_assert=>assert_false( temp9 ).
    READ TABLE lt_finding WITH KEY rule = `NOT-IN-PROFILE` text = `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem has no place in the profile MINIMUM, it is left out` TRANSPORTING NO FIELDS.
    temp14 = sy-subrc.
    temp10 = boolc( temp14 = 0 ).
    cl_abap_unit_assert=>assert_true( temp10 ).

    " the file read: BT-24 names the profile, the rules of EN 16931 are not checked - BR-16 would ask for a line
    lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                 profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate( xml      = lv_xml
                                                   profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
    READ TABLE lt_finding WITH KEY rule = `BR-16` TRANSPORTING NO FIELDS.
    temp15 = sy-subrc.
    temp11 = boolc( temp15 = 0 ).
    cl_abap_unit_assert=>assert_true( temp11 ).

    " BASIC WL: no lines either; BASIC: the rules of EN 16931
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                          profile = zabapdoc_cl_adoc_einv=>profiles-basic_wl ).
    READ TABLE lt_finding WITH KEY rule = `NOT-IN-PROFILE` TRANSPORTING NO FIELDS.
    temp16 = sy-subrc.
    temp12 = boolc( temp16 = 0 ).
    cl_abap_unit_assert=>assert_true( temp12 ).
    CLEAR ls_invoice-currency.
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                          profile = zabapdoc_cl_adoc_einv=>profiles-basic ).
    READ TABLE lt_finding WITH KEY rule = `BR-05` TRANSPORTING NO FIELDS.
    temp17 = sy-subrc.
    temp13 = boolc( temp17 = 0 ).
    cl_abap_unit_assert=>assert_true( temp13 ).

  ENDMETHOD.

  METHOD validate_rounding_in_basic.

    " BASIC and BASIC WL have no BT-114: the validators reject the amount due (BR-CO-16)
    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA temp94 TYPE string_table.
    DATA lt_profile LIKE temp94.
    DATA lv_profile LIKE LINE OF lt_profile.
      DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
      FIELD-SYMBOLS <temp96> LIKE LINE OF lt_finding.
      DATA temp97 LIKE sy-tabix.
    DATA temp14 TYPE xsdboolean.
    DATA temp18 LIKE sy-subrc.
    DATA temp15 TYPE xsdboolean.
    DATA temp19 LIKE sy-subrc.
    ls_invoice = xrechnung_invoice( ).
    ls_invoice-totals-rounding = `0.01`.
    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ).

    CLEAR temp94.
    INSERT `BASIC` INTO TABLE temp94.
    INSERT `BASIC WL` INTO TABLE temp94.
    lt_profile = temp94.
    LOOP AT lt_profile INTO lv_profile.
      lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                                  profile = lv_profile ).
      DELETE lt_finding WHERE rule <> `BR-CO-16`.
      cl_abap_unit_assert=>assert_equals( exp = 1
                                          act = lines( lt_finding )
                                          msg = lv_profile ).
      temp97 = sy-tabix.
      READ TABLE lt_finding INDEX 1 ASSIGNING <temp96>.
      sy-tabix = temp97.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                          act = <temp96>-severity ).
      " the file, which lacks the rounding amount
      lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                                                  profile = lv_profile ) ).
      DELETE lt_finding WHERE rule <> `BR-CO-16`.
      cl_abap_unit_assert=>assert_equals( exp = 1
                                          act = lines( lt_finding )
                                          msg = |the file, { lv_profile }| ).
    ENDLOOP.

    " EN 16931 has a place for it, and MINIMUM shows no paid amount at all
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                          profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
    READ TABLE lt_finding WITH KEY rule = `BR-CO-16` TRANSPORTING NO FIELDS.
    temp18 = sy-subrc.
    temp14 = boolc( temp18 = 0 ).
    cl_abap_unit_assert=>assert_false( temp14 ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                          profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    READ TABLE lt_finding WITH KEY rule = `BR-CO-16` TRANSPORTING NO FIELDS.
    temp19 = sy-subrc.
    temp15 = boolc( temp19 = 0 ).
    cl_abap_unit_assert=>assert_false( temp15 ).

  ENDMETHOD.

  METHOD validate_no_vat_scheme.

    " for the rules a VAT category of another tax scheme is none
    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA temp98 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp99 LIKE LINE OF temp98.
    DATA lv_ubl TYPE string.
    DATA lv_cii TYPE string.
    DATA temp100 TYPE string_table.
    DATA lt_rule LIKE temp100.
    DATA lv_rule LIKE LINE OF lt_rule.
      DATA temp16 TYPE xsdboolean.
      DATA temp17 TYPE xsdboolean.
    ls_invoice = xrechnung_invoice( ).
    CLEAR temp98.
    CLEAR temp99.
    temp99-amount = `10.00`.
    temp99-vat_category = `S`.
    temp99-vat_rate = 19.
    temp99-reason = `Discount`.
    INSERT temp99 INTO TABLE temp98.
    CLEAR temp99.
    temp99-charge = abap_true.
    temp99-amount = `10.00`.
    temp99-vat_category = `S`.
    temp99-vat_rate = 19.
    temp99-reason = `Freight`.
    INSERT temp99 INTO TABLE temp98.
    ls_invoice-t_allowance_charge = temp98.
    lv_ubl = rules_after( invoice = ls_invoice
                                syntax  = `UBL`
                                sub     = `<cbc:ID>VAT</cbc:ID>`
                                with    = `<cbc:ID>GST</cbc:ID>`
                                occ     = 0 ).
    lv_cii = rules_after( invoice = ls_invoice
                                syntax  = `CII`
                                sub     = `<ram:TypeCode>VAT<`
                                with    = `<ram:TypeCode>GST<`
                                occ     = 0 ).
    CLEAR temp100.
    INSERT `BR-32` INTO TABLE temp100.
    INSERT `BR-37` INTO TABLE temp100.
    INSERT `BR-47` INTO TABLE temp100.
    INSERT `BR-CO-04` INTO TABLE temp100.
    lt_rule = temp100.
    LOOP AT lt_rule INTO lv_rule.
      temp16 = boolc( lv_ubl CS |{ lv_rule }:ERROR| ).
      cl_abap_unit_assert=>assert_true( act = temp16
                                        msg = |UBL { lv_rule }: { lv_ubl }| ).
      temp17 = boolc( lv_cii CS |{ lv_rule }:ERROR| ).
      cl_abap_unit_assert=>assert_true( act = temp17
                                        msg = |CII { lv_rule }: { lv_cii }| ).
    ENDLOOP.
    " the case of the letters does not matter
    cl_abap_unit_assert=>assert_initial( rules_after( invoice = xrechnung_invoice( )
                                                      syntax  = `UBL`
                                                      sub     = `<cbc:ID>VAT</cbc:ID>`
                                                      with    = `<cbc:ID> vat </cbc:ID>`
                                                      occ     = 0 ) ).

  ENDMETHOD.

  METHOD validate_amount_currency.

    cl_abap_unit_assert=>assert_equals( exp = `BR-CL-03:ERROR`
                                        act = rules_after( invoice = xrechnung_invoice( )
                                                           syntax  = `UBL`
                                                           sub     = `<cbc:PayableAmount currencyID="EUR">`
                                                           with    = `<cbc:PayableAmount currencyID="EURO">` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `BR-CL-03:ERROR`
                                        act = rules_after( invoice = xrechnung_invoice( )
                                                           syntax  = `UBL`
                                                           sub     = `<cbc:PriceAmount currencyID="EUR">`
                                                           with    = `<cbc:PriceAmount>` ) ).

  ENDMETHOD.

  METHOD validate_empty_period.

    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    FIELD-SYMBOLS <temp102> LIKE LINE OF ls_invoice-t_line.
    DATA temp103 LIKE sy-tabix.
    FIELD-SYMBOLS <temp104> LIKE LINE OF ls_invoice-t_line.
    DATA temp105 LIKE sy-tabix.
    ls_invoice = xrechnung_invoice( ).
    ls_invoice-period_start = `20270101`.
    cl_abap_unit_assert=>assert_equals( exp = `BR-CO-19:ERROR`
                                        act = rules_after( invoice = ls_invoice
                                                           syntax  = `UBL`
                                                           sub     = `<cbc:StartDate>2027-01-01</cbc:StartDate>`
                                                           with    = `` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-CO-19:ERROR`
        act = rules_after( invoice = ls_invoice
                           syntax  = `CII`
                           sub     = `<udt:DateTimeString format="102">20270101</udt:DateTimeString>`
                           with    = `` ) ).
    CLEAR ls_invoice-period_start.
    temp103 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp102>.
    sy-tabix = temp103.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp102>-period_end = `20270131`.
    cl_abap_unit_assert=>assert_equals( exp = `BR-CO-20:ERROR`
                                        act = rules_after( invoice = ls_invoice
                                                           syntax  = `UBL`
                                                           sub     = `<cbc:EndDate>2027-01-31</cbc:EndDate>`
                                                           with    = `` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-CO-20:ERROR`
        act = rules_after( invoice = ls_invoice
                           syntax  = `CII`
                           sub     = `<udt:DateTimeString format="102">20270131</udt:DateTimeString>`
                           with    = `` ) ).

    " a period with the code of the tax point date only is one
    temp105 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp104>.
    sy-tabix = temp105.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR <temp104>-period_end.
    ls_invoice-tax_point_code = `72`.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                             invoice = ls_invoice
                                             syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                             profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ) ).

  ENDMETHOD.

  METHOD validate_date_format.

    " BR-03 of CII takes a date of the format 102 only
    cl_abap_unit_assert=>assert_equals( exp = `BR-03:ERROR`
                                        act = rules_after( invoice = xrechnung_invoice( )
                                                           syntax  = `CII`
                                                           sub     = `format="102">20270115<`
                                                           with    = `format="610">20270115<` ) ).

  ENDMETHOD.

  METHOD validate_second_means.

    " the model has one payment means: another code is not lost without a word
    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA temp106 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp107 LIKE LINE OF temp106.
    DATA lv_xml TYPE string.
    DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp108 TYPE string_table.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp18 TYPE xsdboolean.
    DATA temp20 LIKE sy-subrc.
    ls_invoice = xrechnung_invoice( ).
    ls_invoice-payment-means_code = `58`.
    CLEAR temp106.
    temp107-id = `DE91100000000123456789`.
    INSERT temp107 INTO TABLE temp106.
    temp107-id = `DE02120300000000202051`.
    INSERT temp107 INTO TABLE temp106.
    ls_invoice-payment-t_account = temp106.
    lv_xml = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring( zabapdoc_cl_adoc_einv=>write(
                       invoice = ls_invoice
                       syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                       profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    lv_xml = replace( val  = lv_xml
                      sub  = `<cbc:PaymentMeansCode>58<`
                      with = `<cbc:PaymentMeansCode>30<`
                      occ  = 2 ).
    ls_read = zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).
    cl_abap_unit_assert=>assert_equals( exp = `58`
                                        act = ls_read-payment-means_code ).
    CLEAR temp108.
    INSERT `/Invoice/PaymentMeans/PaymentMeansCode 30` INTO TABLE temp108.
    cl_abap_unit_assert=>assert_equals( exp = temp108
                                        act = zabapdoc_cl_adoc_einv_ubl=>skipped( ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_ubl=>findings( ) ).

    lv_xml = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring( zabapdoc_cl_adoc_einv=>write(
                 invoice = ls_invoice
                 syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                 profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    lv_xml = replace( val  = lv_xml
                      sub  = `<ram:TypeCode>58<`
                      with = `<ram:TypeCode>XY<`
                      occ  = 2 ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).
    READ TABLE lt_finding WITH KEY rule = `BR-CL-16` TRANSPORTING NO FIELDS.
    temp20 = sy-subrc.
    temp18 = boolc( temp20 = 0 ).
    cl_abap_unit_assert=>assert_true( temp18 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( zabapdoc_cl_adoc_einv_cii=>skipped( ) ) ).

  ENDMETHOD.

  METHOD validate_credit_due_date.

    " UBL has the due date of a credit note in the payment means only
    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA lv_xml TYPE xstring.
    DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = xrechnung_invoice( ).
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    CLEAR ls_invoice-payment.
    lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                 syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                                 profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
    ls_read = zabapdoc_cl_adoc_einv=>read( lv_xml ).
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-due_date
                                        act = ls_read-due_date ).
    " 1: instrument not defined (UNTDID 4461)
    cl_abap_unit_assert=>assert_equals( exp = `1`
                                        act = ls_read-payment-means_code ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).

    " no due date: no payment means
    CLEAR ls_invoice-due_date.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv=>write(
                                             invoice = ls_invoice
                                             syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                             profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) )-payment ).

  ENDMETHOD.

  METHOD validate_extended.

    " EXTENDED: the rules of EN 16931, nothing left out; BT-24 of the file names the profile
    DATA ls_invoice TYPE ltcl_einv=>ty_s_invoice_alias.
    DATA lv_xml TYPE xstring.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp19 TYPE xsdboolean.
    DATA temp21 LIKE sy-subrc.
    DATA temp20 TYPE xsdboolean.
    DATA temp22 LIKE sy-subrc.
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
    temp21 = sy-subrc.
    temp19 = boolc( temp21 = 0 ).
    cl_abap_unit_assert=>assert_true( temp19 ).
    READ TABLE lt_finding WITH KEY rule = `NOT-IN-PROFILE` TRANSPORTING NO FIELDS.
    temp22 = sy-subrc.
    temp20 = boolc( temp22 = 0 ).
    cl_abap_unit_assert=>assert_false( temp20 ).

  ENDMETHOD.

  METHOD readme_example.

    " the example of README.md, as it is there
    DATA temp110 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp44 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp45 LIKE LINE OF temp44.
    DATA temp41 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp42 LIKE LINE OF temp41.
    DATA ls_invoice LIKE temp110.
    DATA lv_xml TYPE xstring.
    DATA temp111 TYPE zabapdoc_cl_adoc_einv=>ty_s_totals.
    DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    CLEAR temp110.
    temp110-number = `RE-2027-0001`.
    temp110-issue_date = `20270115`.
    temp110-type_code = zabapdoc_cl_adoc_einv=>type_codes-invoice.
    temp110-currency = `EUR`.
    temp110-due_date = `20270214`.
    temp110-buyer_reference = `04011000-12345-34`.
    CLEAR temp110-seller.
    temp110-seller-name = `ACME GmbH`.
    temp110-seller-vat_id = `DE123456789`.
    CLEAR temp110-seller-electronic_address.
    temp110-seller-electronic_address-id = `invoice@acme.example`.
    temp110-seller-electronic_address-scheme = `EM`.
    CLEAR temp110-seller-address.
    temp110-seller-address-line1 = `Example Street 1`.
    temp110-seller-address-city = `Berlin`.
    temp110-seller-address-post_code = `10115`.
    temp110-seller-address-country = `DE`.
    CLEAR temp110-seller-contact.
    temp110-seller-contact-name = `Accounts receivable`.
    temp110-seller-contact-phone = `+49 30 1234567`.
    temp110-seller-contact-email = `ar@acme.example`.
    CLEAR temp110-buyer.
    temp110-buyer-name = `Example AG`.
    CLEAR temp110-buyer-electronic_address.
    temp110-buyer-electronic_address-id = `invoices@example.example`.
    temp110-buyer-electronic_address-scheme = `EM`.
    CLEAR temp110-buyer-address.
    temp110-buyer-address-line1 = `Sample Road 2`.
    temp110-buyer-address-city = `Hamburg`.
    temp110-buyer-address-post_code = `20095`.
    temp110-buyer-address-country = `DE`.
    CLEAR temp110-delivery.
    temp110-delivery-date = `20270110`.
    CLEAR temp110-payment.
    temp110-payment-means_code = `58`.
    CLEAR temp44.
    temp45-id = `DE91100000000123456789`.
    INSERT temp45 INTO TABLE temp44.
    temp110-payment-t_account = temp44.
    temp110-payment-terms = `Payable within 30 days net`.
    CLEAR temp41.
    temp42-id = `1`.
    temp42-name = `Pump`.
    temp42-quantity = 12.
    temp42-unit = `C62`.
    temp42-net_price = `100.00`.
    temp42-vat_category = `S`.
    temp42-vat_rate = 19.
    INSERT temp42 INTO TABLE temp41.
    temp110-t_line = temp41.
    ls_invoice = temp110.

    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ).

    lv_xml = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                 syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                                 profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).

    " what README says of it: the amounts, no finding, the same invoice read back
    CLEAR temp111.
    temp111-line_total = `1200.00`.
    temp111-net_total = `1200.00`.
    temp111-vat_total = `228.00`.
    temp111-gross_total = `1428.00`.
    temp111-due = `1428.00`.
    cl_abap_unit_assert=>assert_equals( exp = temp111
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
    FIELD-SYMBOLS <temp112> LIKE LINE OF ls_invoice-t_line.
    DATA temp113 LIKE sy-tabix.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp21 TYPE xsdboolean.
    DATA temp23 LIKE sy-subrc.
    DATA temp24 LIKE sy-subrc.
    DATA temp25 LIKE sy-tabix.
    FIELD-SYMBOLS <temp114> LIKE LINE OF lt_finding.
    DATA temp115 LIKE sy-tabix.
    FIELD-SYMBOLS <temp116> LIKE LINE OF lt_finding.
    DATA temp117 LIKE sy-tabix.
    ls_invoice = xrechnung_invoice( ).
    temp113 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp112>.
    sy-tabix = temp113.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp112>-unit = `PIECE`.

    " an empty BT-24 is the profile's
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                                profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
    temp24 = sy-subrc.
    temp25 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-01` TRANSPORTING NO FIELDS.
    temp23 = sy-subrc.
    sy-subrc = temp24.
    sy-tabix = temp25.
    temp21 = boolc( temp23 = 0 ).
    cl_abap_unit_assert=>assert_false( temp21 ).
    " BR-CL-23 an error in EN 16931, a warning in XRechnung
    temp115 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-CL-23` ASSIGNING <temp114>.
    sy-tabix = temp115.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                        act = <temp114>-severity ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                          profile = `xrechnung` ).
    temp117 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-CL-23` ASSIGNING <temp116>.
    sy-tabix = temp117.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = <temp116>-severity ).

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
    DATA ls_reference TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_document LIKE ls_reference.
    FIELD-SYMBOLS <temp118> LIKE LINE OF ls_document-t_line.
    DATA temp119 LIKE sy-tabix.
    FIELD-SYMBOLS <temp120> LIKE LINE OF ls_document-t_line.
    DATA temp121 LIKE sy-tabix.
    FIELD-SYMBOLS <temp122> LIKE LINE OF ls_document-t_line.
    DATA temp123 LIKE sy-tabix.
    DATA ls_duplicate TYPE zabapdoc_cl_adoc_einv=>ty_s_line.
    FIELD-SYMBOLS <temp43> LIKE LINE OF ls_document-t_line.
    DATA temp44 LIKE sy-tabix.
    DATA temp124 TYPE zabapdoc_cl_adoc_einv=>ty_s_line.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    FIELD-SYMBOLS <temp125> LIKE LINE OF lt_finding.
    DATA temp126 LIKE sy-tabix.
    ls_reference = zabapdoc_cl_adoc_einv_demo=>invoice( ).
    ls_document = ls_reference.
    SORT ls_document-t_line BY id DESCENDING.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>compare( expected = ls_reference actual = ls_document ) ).
    temp119 = sy-tabix.
    READ TABLE ls_document-t_line INDEX 1 ASSIGNING <temp118>.
    sy-tabix = temp119.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp118>-quantity = 777.
    temp121 = sy-tabix.
    READ TABLE ls_document-t_line INDEX 1 ASSIGNING <temp120>.
    sy-tabix = temp121.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp120>-net_price = 12.
    temp123 = sy-tabix.
    READ TABLE ls_document-t_line INDEX 1 ASSIGNING <temp122>.
    sy-tabix = temp123.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp122>-vat_rate = 23.
    DELETE ls_document-t_line INDEX 2.
    temp44 = sy-tabix.
    READ TABLE ls_document-t_line INDEX 1 ASSIGNING <temp43>.
    sy-tabix = temp44.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_duplicate = <temp43>.
    INSERT ls_duplicate INTO TABLE ls_document-t_line.
    CLEAR temp124.
    temp124-id = `unknown`.
    INSERT temp124 INTO TABLE ls_document-t_line.
    ls_document-currency = `USD`.
    ls_document-totals-due = 12.
    lt_finding = zabapdoc_cl_adoc_einv=>compare( expected = ls_reference actual = ls_document ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_finding ) exp = 8 ).
    temp126 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `MISSING` ASSIGNING <temp125>.
    sy-tabix = temp126.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( act = <temp125>-text exp = `Missing line` ).
  ENDMETHOD.
ENDCLASS.
