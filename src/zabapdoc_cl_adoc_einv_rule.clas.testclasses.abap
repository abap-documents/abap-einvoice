"! The rules of EN 16931: an invoice that breaks none, and for every rule one that
"! breaks it
CLASS ltcl_rule DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PUBLIC SECTION.

    "! An invoice that breaks none of the rules: one line at 19 %, a credit transfer
    CLASS-METHODS valid
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

  PRIVATE SECTION.
    METHODS valid_breaks_none  FOR TESTING.
    METHODS presence_document  FOR TESTING.
    METHODS presence_parties   FOR TESTING.
    METHODS presence_lines     FOR TESTING.
    METHODS presence_charges   FOR TESTING.
    METHODS presence_payment   FOR TESTING.
    METHODS presence_other     FOR TESTING.
    METHODS conditions         FOR TESTING.
    METHODS calculations       FOR TESTING.
    METHODS code_lists         FOR TESTING.
    METHODS graded             FOR TESTING.
    METHODS single_breakdown_row FOR TESTING.
    METHODS vat_s FOR TESTING.
    METHODS vat_z FOR TESTING.
    METHODS vat_e FOR TESTING.
    METHODS vat_ae FOR TESTING.
    METHODS vat_ic FOR TESTING.
    METHODS vat_g FOR TESTING.
    METHODS vat_o FOR TESTING.
    METHODS vat_af FOR TESTING.
    METHODS vat_ag FOR TESTING.
    METHODS vat_b FOR TESTING.

    "! The valid invoice with its line in another VAT category: a VAT breakdown, totals,
    "! the exemption reason and the parties the category asks for
    CLASS-METHODS of_category
      IMPORTING
        category      TYPE string
        rate          TYPE zabapdoc_cl_adoc_einv=>ty_percent
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! The invoice breaks the rule - and that rule is reported
    CLASS-METHODS assert_breaks
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        rule    TYPE string.

ENDCLASS.


CLASS ltcl_rule IMPLEMENTATION.

  METHOD valid.
    DATA temp5 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp1 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp4 LIKE LINE OF temp3.

    CLEAR result.
    result-number = `RE-2027-0001`.
    result-issue_date = `20270115`.
    result-type_code = `380`.
    result-currency = `EUR`.
    result-due_date = `20270214`.
    result-buyer_reference = `04011000-12345-34`.
    result-business_process = `urn:fdc:peppol.eu:2017:poacc:billing:01:1.0`.
    result-specification_id = `urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0`.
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

  METHOD assert_breaks.

    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 LIKE sy-subrc.
    lt_finding = zabapdoc_cl_adoc_einv_rule=>check( invoice ).
    READ TABLE lt_finding WITH KEY rule = rule TRANSPORTING NO FIELDS.
    temp2 = sy-subrc.
    temp1 = boolc( temp2 = 0 ).
    cl_abap_unit_assert=>assert_true( act = temp1
                                      msg = |{ rule } is not reported| ).

  ENDMETHOD.

  METHOD valid_breaks_none.

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule=>check( valid( ) ) ).

  ENDMETHOD.

  METHOD presence_document.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = valid( ).
    CLEAR ls_invoice-specification_id.
    assert_breaks( invoice = ls_invoice rule = `BR-01` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-number.
    assert_breaks( invoice = ls_invoice rule = `BR-02` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-issue_date.
    assert_breaks( invoice = ls_invoice rule = `BR-03` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-type_code.
    assert_breaks( invoice = ls_invoice rule = `BR-04` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-currency.
    assert_breaks( invoice = ls_invoice rule = `BR-05` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-t_line.
    assert_breaks( invoice = ls_invoice rule = `BR-16` ).

    ls_invoice = valid( ).
    ls_invoice-period_start = `20270131`.
    ls_invoice-period_end = `20270101`.
    assert_breaks( invoice = ls_invoice rule = `BR-29` ).

  ENDMETHOD.

  METHOD presence_parties.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp1 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp2 LIKE LINE OF temp1.
    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-name.
    assert_breaks( invoice = ls_invoice rule = `BR-06` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-buyer-name.
    assert_breaks( invoice = ls_invoice rule = `BR-07` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-address.
    assert_breaks( invoice = ls_invoice rule = `BR-08` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-address-country.
    assert_breaks( invoice = ls_invoice rule = `BR-09` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-buyer-address.
    assert_breaks( invoice = ls_invoice rule = `BR-10` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-buyer-address-country.
    assert_breaks( invoice = ls_invoice rule = `BR-11` ).

    ls_invoice = valid( ).
    CLEAR temp1.
    temp2-id = `P-1`.
    INSERT temp2 INTO TABLE temp1.
    ls_invoice-payee-t_id = temp1.
    assert_breaks( invoice = ls_invoice rule = `BR-17` ).

    ls_invoice = valid( ).
    ls_invoice-tax_representative-vat_id = `DE111111111`.
    assert_breaks( invoice = ls_invoice rule = `BR-18` ).
    assert_breaks( invoice = ls_invoice rule = `BR-19` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-tax_representative.
    ls_invoice-tax_representative-name = `Rep`.
    CLEAR ls_invoice-tax_representative-address.
    ls_invoice-tax_representative-address-city = `Munich`.
    assert_breaks( invoice = ls_invoice rule = `BR-20` ).
    assert_breaks( invoice = ls_invoice rule = `BR-56` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-electronic_address-scheme.
    assert_breaks( invoice = ls_invoice rule = `BR-62` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-buyer-electronic_address-scheme.
    assert_breaks( invoice = ls_invoice rule = `BR-63` ).

  ENDMETHOD.

  METHOD presence_lines.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp3> LIKE LINE OF ls_invoice-t_line.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF ls_invoice-t_line.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF ls_invoice-t_line.
    DATA temp8 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF ls_invoice-t_line.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF ls_invoice-t_line.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF ls_invoice-t_line.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp15> LIKE LINE OF ls_invoice-t_line.
    DATA temp16 LIKE sy-tabix.
    FIELD-SYMBOLS <temp17> LIKE LINE OF ls_invoice-t_line.
    DATA temp18 LIKE sy-tabix.
    DATA temp5 TYPE zabapdoc_cl_adoc_einv=>ty_t_attribute.
    DATA temp7 LIKE LINE OF temp5.
    FIELD-SYMBOLS <temp19> LIKE LINE OF ls_invoice-t_line.
    DATA temp20 LIKE sy-tabix.
    FIELD-SYMBOLS <temp21> LIKE LINE OF ls_invoice-t_line.
    DATA temp22 LIKE sy-tabix.
    DATA temp9 TYPE zabapdoc_cl_adoc_einv=>ty_t_classification.
    DATA temp11 LIKE LINE OF temp9.
    ls_invoice = valid( ).
    temp4 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR <temp3>-id.
    assert_breaks( invoice = ls_invoice rule = `BR-21` ).

    ls_invoice = valid( ).
    temp6 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR <temp5>-unit.
    assert_breaks( invoice = ls_invoice rule = `BR-23` ).

    ls_invoice = valid( ).
    temp8 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR <temp7>-name.
    assert_breaks( invoice = ls_invoice rule = `BR-25` ).

    ls_invoice = valid( ).
    temp10 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp9>-net_price = -1.
    assert_breaks( invoice = ls_invoice rule = `BR-27` ).

    ls_invoice = valid( ).
    temp12 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp11>-gross_price = -1.
    assert_breaks( invoice = ls_invoice rule = `BR-28` ).

    ls_invoice = valid( ).
    temp14 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp13>-period_start = `20270131`.
    temp16 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp15>-period_end = `20270101`.
    assert_breaks( invoice = ls_invoice rule = `BR-30` ).

    ls_invoice = valid( ).
    temp18 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR temp5.
    temp7-name = `Colour`.
    INSERT temp7 INTO TABLE temp5.
    <temp17>-t_attribute = temp5.
    assert_breaks( invoice = ls_invoice rule = `BR-54` ).

    ls_invoice = valid( ).
    temp20 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp19>.
    sy-tabix = temp20.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp19>-standard_id-id = `4012345000009`.
    assert_breaks( invoice = ls_invoice rule = `BR-64` ).

    ls_invoice = valid( ).
    temp22 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR temp9.
    temp11-id = `42121500`.
    INSERT temp11 INTO TABLE temp9.
    <temp21>-t_classification = temp9.
    assert_breaks( invoice = ls_invoice rule = `BR-65` ).

  ENDMETHOD.

  METHOD presence_charges.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp23 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp24 LIKE LINE OF temp23.
    DATA temp25 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp26 LIKE LINE OF temp25.
    FIELD-SYMBOLS <temp27> LIKE LINE OF ls_invoice-t_line.
    DATA temp28 LIKE sy-tabix.
    DATA temp12 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp13 LIKE LINE OF temp12.
    FIELD-SYMBOLS <temp29> LIKE LINE OF ls_invoice-t_line.
    DATA temp30 LIKE sy-tabix.
    DATA temp14 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp15 LIKE LINE OF temp14.
    FIELD-SYMBOLS <temp31> LIKE LINE OF ls_invoice-t_vat.
    DATA temp32 LIKE sy-tabix.
    ls_invoice = valid( ).
    CLEAR temp23.
    temp24-charge = abap_false.
    temp24-amount = 1.
    INSERT temp24 INTO TABLE temp23.
    ls_invoice-t_allowance_charge = temp23.
    assert_breaks( invoice = ls_invoice rule = `BR-32` ).
    assert_breaks( invoice = ls_invoice rule = `BR-33` ).

    CLEAR temp25.
    temp26-charge = abap_true.
    temp26-amount = 1.
    INSERT temp26 INTO TABLE temp25.
    ls_invoice-t_allowance_charge = temp25.
    assert_breaks( invoice = ls_invoice rule = `BR-37` ).
    assert_breaks( invoice = ls_invoice rule = `BR-38` ).

    ls_invoice = valid( ).
    temp28 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp27>.
    sy-tabix = temp28.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR temp12.
    temp13-charge = abap_false.
    temp13-amount = 1.
    INSERT temp13 INTO TABLE temp12.
    <temp27>-t_allowance_charge = temp12.
    assert_breaks( invoice = ls_invoice rule = `BR-42` ).

    temp30 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp29>.
    sy-tabix = temp30.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR temp14.
    temp15-charge = abap_true.
    temp15-amount = 1.
    INSERT temp15 INTO TABLE temp14.
    <temp29>-t_allowance_charge = temp14.
    assert_breaks( invoice = ls_invoice rule = `BR-44` ).

    ls_invoice = valid( ).
    temp32 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp31>.
    sy-tabix = temp32.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR <temp31>-category.
    assert_breaks( invoice = ls_invoice rule = `BR-47` ).

  ENDMETHOD.

  METHOD presence_payment.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp33 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp34 LIKE LINE OF temp33.
    ls_invoice = valid( ).
    CLEAR ls_invoice-payment-means_code.
    assert_breaks( invoice = ls_invoice rule = `BR-49` ).

    ls_invoice = valid( ).
    CLEAR temp33.
    temp34-name = `ACME GmbH`.
    INSERT temp34 INTO TABLE temp33.
    ls_invoice-payment-t_account = temp33.
    assert_breaks( invoice = ls_invoice rule = `BR-50` ).
    assert_breaks( invoice = ls_invoice rule = `BR-61` ).

    ls_invoice = valid( ).
    ls_invoice-payment-card-holder = `Example Person`.
    assert_breaks( invoice = ls_invoice rule = `BR-51` ).

  ENDMETHOD.

  METHOD presence_other.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp35 TYPE zabapdoc_cl_adoc_einv=>ty_t_attachment.
    DATA temp36 LIKE LINE OF temp35.
    DATA temp37 TYPE zabapdoc_cl_adoc_einv=>ty_t_preceding.
    DATA temp38 LIKE LINE OF temp37.
    ls_invoice = valid( ).
    CLEAR temp35.
    temp36-description = `Timesheet`.
    INSERT temp36 INTO TABLE temp35.
    ls_invoice-t_attachment = temp35.
    assert_breaks( invoice = ls_invoice rule = `BR-52` ).

    ls_invoice = valid( ).
    ls_invoice-tax_currency = `USD`.
    assert_breaks( invoice = ls_invoice rule = `BR-53` ).

    ls_invoice = valid( ).
    CLEAR temp37.
    temp38-issue_date = `20261201`.
    INSERT temp38 INTO TABLE temp37.
    ls_invoice-t_preceding = temp37.
    assert_breaks( invoice = ls_invoice rule = `BR-55` ).

    ls_invoice = valid( ).
    ls_invoice-delivery-address-city = `Hamburg`.
    assert_breaks( invoice = ls_invoice rule = `BR-57` ).

  ENDMETHOD.

  METHOD conditions.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp39> LIKE LINE OF ls_invoice-t_line.
    DATA temp40 LIKE sy-tabix.
    DATA temp41 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp42 LIKE LINE OF temp41.
    DATA temp43 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp44 LIKE LINE OF temp43.
    FIELD-SYMBOLS <temp45> LIKE LINE OF ls_invoice-t_line.
    DATA temp46 LIKE sy-tabix.
    DATA temp16 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp17 LIKE LINE OF temp16.
    FIELD-SYMBOLS <temp47> LIKE LINE OF ls_invoice-t_line.
    DATA temp48 LIKE sy-tabix.
    DATA temp18 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp19 LIKE LINE OF temp18.
    ls_invoice = valid( ).
    ls_invoice-tax_point_date = `20270115`.
    ls_invoice-tax_point_code = `5`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-03` ).

    ls_invoice = valid( ).
    temp40 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp39>.
    sy-tabix = temp40.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR <temp39>-vat_category.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-04` ).

    ls_invoice = valid( ).
    ls_invoice-seller-vat_id = `123456789`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-09` ).
    ls_invoice = valid( ).
    ls_invoice-buyer-vat_id = `XX123`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-09` ).
    " Greece is EL, not GR
    ls_invoice-buyer-vat_id = `EL123456789`.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ) ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-18` ).

    ls_invoice = valid( ).
    CLEAR temp41.
    temp42-charge = abap_false.
    temp42-amount = 1.
    temp42-vat_category = `S`.
    temp42-vat_rate = 19.
    INSERT temp42 INTO TABLE temp41.
    ls_invoice-t_allowance_charge = temp41.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-21` ).
    CLEAR temp43.
    temp44-charge = abap_true.
    temp44-amount = 1.
    temp44-vat_category = `S`.
    temp44-vat_rate = 19.
    INSERT temp44 INTO TABLE temp43.
    ls_invoice-t_allowance_charge = temp43.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-22` ).

    ls_invoice = valid( ).
    temp46 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp45>.
    sy-tabix = temp46.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR temp16.
    temp17-charge = abap_false.
    temp17-amount = 1.
    INSERT temp17 INTO TABLE temp16.
    <temp45>-t_allowance_charge = temp16.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-23` ).
    temp48 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp47>.
    sy-tabix = temp48.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR temp18.
    temp19-charge = abap_true.
    temp19-amount = 1.
    INSERT temp19 INTO TABLE temp18.
    <temp47>-t_allowance_charge = temp18.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-24` ).

    ls_invoice = valid( ).
    CLEAR: ls_invoice-due_date, ls_invoice-payment-terms.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-25` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-vat_id.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-26` ).

  ENDMETHOD.

  METHOD calculations.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp49> LIKE LINE OF ls_invoice-t_line.
    DATA temp50 LIKE sy-tabix.
    FIELD-SYMBOLS <temp51> LIKE LINE OF ls_invoice-t_vat.
    DATA temp52 LIKE sy-tabix.
    FIELD-SYMBOLS <temp53> LIKE LINE OF ls_invoice-t_line.
    DATA temp54 LIKE sy-tabix.
    DATA temp55 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp56 LIKE LINE OF temp55.
    ls_invoice = valid( ).
    temp50 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp49>.
    sy-tabix = temp50.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp49>-net_amount = `1199.99`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-10` ).

    ls_invoice = valid( ).
    ls_invoice-totals-allowance_total = 1.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-11` ).

    ls_invoice = valid( ).
    ls_invoice-totals-charge_total = 1.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-12` ).

    ls_invoice = valid( ).
    ls_invoice-totals-net_total = `1199.00`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-13` ).

    ls_invoice = valid( ).
    ls_invoice-totals-vat_total = `228.01`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-14` ).

    ls_invoice = valid( ).
    ls_invoice-totals-gross_total = `1428.01`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-15` ).

    ls_invoice = valid( ).
    ls_invoice-totals-due = `1000.00`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-16` ).

    ls_invoice = valid( ).
    temp52 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp51>.
    sy-tabix = temp52.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp51>-tax_amount = `228.01`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-17` ).

    " what calculate( ) fills breaks none of them
    ls_invoice = valid( ).
    temp54 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp53>.
    sy-tabix = temp54.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp53>-net_price = `0.125`.
    CLEAR temp55.
    temp56-charge = abap_false.
    temp56-base_amount = `1.50`.
    temp56-percent = 10.
    temp56-vat_category = `S`.
    temp56-vat_rate = 19.
    temp56-reason = `Discount`.
    INSERT temp56 INTO TABLE temp55.
    ls_invoice-t_allowance_charge = temp55.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule=>check(
                                             zabapdoc_cl_adoc_einv=>calculate( ls_invoice ) ) ).

  ENDMETHOD.

  METHOD code_lists.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp57 TYPE zabapdoc_cl_adoc_einv=>ty_t_note.
    DATA temp58 LIKE LINE OF temp57.
    DATA temp59 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp60 LIKE LINE OF temp59.
    FIELD-SYMBOLS <temp61> LIKE LINE OF ls_invoice-t_line.
    DATA temp62 LIKE sy-tabix.
    DATA temp20 TYPE zabapdoc_cl_adoc_einv=>ty_t_classification.
    DATA temp21 LIKE LINE OF temp20.
    FIELD-SYMBOLS <temp63> LIKE LINE OF ls_invoice-t_line.
    DATA temp64 LIKE sy-tabix.
    DATA temp65 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp66 LIKE LINE OF temp65.
    FIELD-SYMBOLS <temp67> LIKE LINE OF ls_invoice-t_line.
    DATA temp68 LIKE sy-tabix.
    DATA temp69 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp70 LIKE LINE OF temp69.
    DATA temp71 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp72 LIKE LINE OF temp71.
    FIELD-SYMBOLS <temp22> LIKE LINE OF ls_invoice-t_line.
    DATA temp23 LIKE sy-tabix.
    FIELD-SYMBOLS <temp24> LIKE LINE OF ls_invoice-t_line.
    DATA temp25 LIKE sy-tabix.
    FIELD-SYMBOLS <temp26> LIKE LINE OF ls_invoice-t_line.
    DATA temp27 LIKE sy-tabix.
    FIELD-SYMBOLS <temp73> LIKE LINE OF ls_invoice-t_vat.
    DATA temp74 LIKE sy-tabix.
    FIELD-SYMBOLS <temp75> LIKE LINE OF ls_invoice-t_line.
    DATA temp76 LIKE sy-tabix.
    DATA temp77 TYPE zabapdoc_cl_adoc_einv=>ty_t_attachment.
    DATA temp78 LIKE LINE OF temp77.
    FIELD-SYMBOLS <temp79> LIKE LINE OF ls_invoice-t_line.
    DATA temp80 LIKE sy-tabix.
    DATA temp81 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp82 LIKE LINE OF temp81.
    DATA temp83 TYPE zabapdoc_cl_adoc_einv=>ty_t_note.
    DATA temp84 LIKE LINE OF temp83.
    ls_invoice = valid( ).
    ls_invoice-type_code = `999`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-01` ).

    ls_invoice = valid( ).
    ls_invoice-currency = `EURO`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-04` ).

    ls_invoice = valid( ).
    ls_invoice-tax_currency = `ABC`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-05` ).

    ls_invoice = valid( ).
    ls_invoice-tax_point_code = `3`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-06` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-object_id.
    ls_invoice-object_id-id = `OBJ-9`.
    ls_invoice-object_id-scheme = `Q9Z`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-07` ).

    ls_invoice = valid( ).
    CLEAR temp57.
    temp58-subject_code = `XYZ1`.
    temp58-text = `Note`.
    INSERT temp58 INTO TABLE temp57.
    ls_invoice-t_note = temp57.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-08` ).

    ls_invoice = valid( ).
    CLEAR temp59.
    temp60-id = `4000001123452`.
    temp60-scheme = `9999`.
    INSERT temp60 INTO TABLE temp59.
    ls_invoice-seller-t_id = temp59.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-10` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-legal_id.
    ls_invoice-seller-legal_id-id = `HRB 12345`.
    ls_invoice-seller-legal_id-scheme = `HRB`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-11` ).

    ls_invoice = valid( ).
    temp62 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp61>.
    sy-tabix = temp62.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR temp20.
    temp21-id = `42121500`.
    temp21-scheme = `QQ`.
    INSERT temp21 INTO TABLE temp20.
    <temp61>-t_classification = temp20.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-13` ).

    ls_invoice = valid( ).
    ls_invoice-buyer-address-country = `XY`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-14` ).

    ls_invoice = valid( ).
    temp64 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp63>.
    sy-tabix = temp64.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp63>-origin_country = `XY`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-15` ).

    ls_invoice = valid( ).
    ls_invoice-payment-means_code = `999`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-16` ).

    ls_invoice = valid( ).
    CLEAR temp65.
    temp66-charge = abap_true.
    temp66-amount = 0.
    temp66-vat_category = `X`.
    temp66-reason = `Freight`.
    INSERT temp66 INTO TABLE temp65.
    ls_invoice-t_allowance_charge = temp65.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-17` ).

    ls_invoice = valid( ).
    temp68 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp67>.
    sy-tabix = temp68.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp67>-vat_category = `X`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-18` ).

    ls_invoice = valid( ).
    CLEAR temp69.
    temp70-charge = abap_false.
    temp70-amount = 0.
    temp70-vat_category = `S`.
    temp70-vat_rate = 19.
    temp70-reason_code = `FC`.
    INSERT temp70 INTO TABLE temp69.
    ls_invoice-t_allowance_charge = temp69.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-19` ).

    ls_invoice = valid( ).
    CLEAR temp71.
    temp72-charge = abap_true.
    temp72-amount = 0.
    temp72-vat_category = `S`.
    temp72-vat_rate = 19.
    temp72-reason_code = `95`.
    INSERT temp72 INTO TABLE temp71.
    ls_invoice-t_allowance_charge = temp71.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-20` ).

    ls_invoice = valid( ).
    temp23 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp22>.
    sy-tabix = temp23.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR <temp22>-standard_id.
    temp25 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp24>.
    sy-tabix = temp25.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp24>-standard_id-id = `4012345000009`.
    temp27 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp26>.
    sy-tabix = temp27.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp26>-standard_id-scheme = `GTIN`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-21` ).

    ls_invoice = valid( ).
    temp74 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp73>.
    sy-tabix = temp74.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp73>-exemption_code = `VATEX-XX`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-22` ).

    ls_invoice = valid( ).
    temp76 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp75>.
    sy-tabix = temp76.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp75>-unit = `PIECE`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-23` ).

    ls_invoice = valid( ).
    CLEAR temp77.
    temp78-id = `TS-1`.
    temp78-mime_code = `application/zip`.
    INSERT temp78 INTO TABLE temp77.
    ls_invoice-t_attachment = temp77.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-24` ).

    ls_invoice = valid( ).
    ls_invoice-seller-electronic_address-scheme = `MAIL`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-25` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-delivery-location_id.
    ls_invoice-delivery-location_id-id = `4000001987658`.
    ls_invoice-delivery-location_id-scheme = `GLN`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-26` ).

    " a code of the list breaks none
    ls_invoice = valid( ).
    temp80 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp79>.
    sy-tabix = temp80.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp79>-unit = `H87`.
    CLEAR temp81.
    temp82-id = `4000001123452`.
    temp82-scheme = `0088`.
    INSERT temp82 INTO TABLE temp81.
    ls_invoice-seller-t_id = temp81.
    CLEAR temp83.
    temp84-subject_code = `AAI`.
    temp84-text = `Note`.
    INSERT temp84 INTO TABLE temp83.
    ls_invoice-t_note = temp83.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ) ).

  ENDMETHOD.

  METHOD of_category.
    FIELD-SYMBOLS <temp85> LIKE LINE OF result-t_line.
    DATA temp86 LIKE sy-tabix.
    FIELD-SYMBOLS <temp87> LIKE LINE OF result-t_line.
    DATA temp88 LIKE sy-tabix.
      FIELD-SYMBOLS <temp89> LIKE LINE OF result-t_vat.
      DATA temp90 LIKE sy-tabix.

    result = valid( ).
    temp86 = sy-tabix.
    READ TABLE result-t_line INDEX 1 ASSIGNING <temp85>.
    sy-tabix = temp86.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp85>-vat_category = category.
    temp88 = sy-tabix.
    READ TABLE result-t_line INDEX 1 ASSIGNING <temp87>.
    sy-tabix = temp88.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp87>-vat_rate = rate.
    result = zabapdoc_cl_adoc_einv=>calculate( result ).
    IF category = `E` OR category = `AE` OR category = `K` OR category = `G` OR category = `O`.
      temp90 = sy-tabix.
      READ TABLE result-t_vat INDEX 1 ASSIGNING <temp89>.
      sy-tabix = temp90.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp89>-exemption_reason = `Exempt`.
    ENDIF.
    IF category = `AE` OR category = `K`.
      result-buyer-vat_id = `FR12345678901`.
    ENDIF.
    IF category = `K`.
      result-delivery-address-country = `FR`.
    ENDIF.
    IF category = `O`.
      CLEAR result-seller-vat_id.
      result-seller-legal_id-id = `HRB 12345`.
    ENDIF.

  ENDMETHOD.

  METHOD vat_s.

    DATA ls_valid TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice LIKE ls_valid.
    DATA temp91 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp92 LIKE LINE OF temp91.
    FIELD-SYMBOLS <temp93> LIKE LINE OF ls_invoice-t_line.
    DATA temp94 LIKE sy-tabix.
    DATA temp95 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp96 LIKE LINE OF temp95.
    FIELD-SYMBOLS <temp97> LIKE LINE OF ls_invoice-t_vat.
    DATA temp98 LIKE sy-tabix.
    FIELD-SYMBOLS <temp28> LIKE LINE OF ls_invoice-t_vat.
    DATA temp29 LIKE sy-tabix.
    FIELD-SYMBOLS <temp99> LIKE LINE OF ls_invoice-t_vat.
    DATA temp100 LIKE sy-tabix.
    FIELD-SYMBOLS <temp30> LIKE LINE OF ls_invoice-t_vat.
    DATA temp31 LIKE sy-tabix.
    FIELD-SYMBOLS <temp101> LIKE LINE OF ls_invoice-t_vat.
    DATA temp102 LIKE sy-tabix.
    ls_valid = of_category( category = `S` rate = 19 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `S` ).
    ls_invoice = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-S-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-S-02` ).
    CLEAR temp91.
    temp92-charge = abap_false.
    temp92-vat_category = `S`.
    temp92-vat_rate = 19.
    temp92-reason = `Discount`.
    INSERT temp92 INTO TABLE temp91.
    temp92-charge = abap_true.
    temp92-vat_category = `S`.
    temp92-vat_rate = 19.
    temp92-reason = `Freight`.
    INSERT temp92 INTO TABLE temp91.
    ls_invoice-t_allowance_charge = temp91.
    assert_breaks( invoice = ls_invoice rule = `BR-S-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-S-04` ).

    ls_invoice = ls_valid.
    temp94 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp93>.
    sy-tabix = temp94.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp93>-vat_rate = 0.
    CLEAR temp95.
    temp96-charge = abap_false.
    temp96-vat_category = `S`.
    temp96-vat_rate = 0.
    temp96-reason = `Discount`.
    INSERT temp96 INTO TABLE temp95.
    temp96-charge = abap_true.
    temp96-vat_category = `S`.
    temp96-vat_rate = 0.
    temp96-reason = `Freight`.
    INSERT temp96 INTO TABLE temp95.
    ls_invoice-t_allowance_charge = temp95.
    assert_breaks( invoice = ls_invoice rule = `BR-S-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-S-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-S-07` ).

    ls_invoice = ls_valid.
    temp98 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp97>.
    sy-tabix = temp98.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp29 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp28>.
    sy-tabix = temp29.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp97>-taxable_amount = <temp28>-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-S-08` ).

    ls_invoice = ls_valid.
    temp100 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp99>.
    sy-tabix = temp100.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp31 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp30>.
    sy-tabix = temp31.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp99>-tax_amount = <temp30>-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-S-09` ).

    ls_invoice = ls_valid.
    temp102 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp101>.
    sy-tabix = temp102.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp101>-exemption_reason = `Exempt`.
    assert_breaks( invoice = ls_invoice rule = `BR-S-10` ).

  ENDMETHOD.

  METHOD vat_z.

    DATA ls_valid TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice LIKE ls_valid.
    DATA temp103 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp104 LIKE LINE OF temp103.
    FIELD-SYMBOLS <temp105> LIKE LINE OF ls_invoice-t_line.
    DATA temp106 LIKE sy-tabix.
    DATA temp107 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp108 LIKE LINE OF temp107.
    FIELD-SYMBOLS <temp109> LIKE LINE OF ls_invoice-t_vat.
    DATA temp110 LIKE sy-tabix.
    FIELD-SYMBOLS <temp32> LIKE LINE OF ls_invoice-t_vat.
    DATA temp33 LIKE sy-tabix.
    FIELD-SYMBOLS <temp111> LIKE LINE OF ls_invoice-t_vat.
    DATA temp112 LIKE sy-tabix.
    FIELD-SYMBOLS <temp34> LIKE LINE OF ls_invoice-t_vat.
    DATA temp35 LIKE sy-tabix.
    FIELD-SYMBOLS <temp113> LIKE LINE OF ls_invoice-t_vat.
    DATA temp114 LIKE sy-tabix.
    ls_valid = of_category( category = `Z` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `Z` ).
    ls_invoice = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-02` ).
    CLEAR temp103.
    temp104-charge = abap_false.
    temp104-vat_category = `Z`.
    temp104-vat_rate = 0.
    temp104-reason = `Discount`.
    INSERT temp104 INTO TABLE temp103.
    temp104-charge = abap_true.
    temp104-vat_category = `Z`.
    temp104-vat_rate = 0.
    temp104-reason = `Freight`.
    INSERT temp104 INTO TABLE temp103.
    ls_invoice-t_allowance_charge = temp103.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-Z-04` ).

    ls_invoice = ls_valid.
    temp106 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp105>.
    sy-tabix = temp106.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp105>-vat_rate = 5.
    CLEAR temp107.
    temp108-charge = abap_false.
    temp108-vat_category = `Z`.
    temp108-vat_rate = 5.
    temp108-reason = `Discount`.
    INSERT temp108 INTO TABLE temp107.
    temp108-charge = abap_true.
    temp108-vat_category = `Z`.
    temp108-vat_rate = 5.
    temp108-reason = `Freight`.
    INSERT temp108 INTO TABLE temp107.
    ls_invoice-t_allowance_charge = temp107.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-Z-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-Z-07` ).

    ls_invoice = ls_valid.
    temp110 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp109>.
    sy-tabix = temp110.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp33 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp109>-taxable_amount = <temp32>-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-08` ).

    ls_invoice = ls_valid.
    temp112 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp111>.
    sy-tabix = temp112.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp35 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp111>-tax_amount = <temp34>-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-09` ).

    ls_invoice = ls_valid.
    temp114 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp113>.
    sy-tabix = temp114.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp113>-exemption_reason = `Exempt`.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-10` ).

  ENDMETHOD.

  METHOD vat_e.

    DATA ls_valid TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice LIKE ls_valid.
    DATA temp115 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp116 LIKE LINE OF temp115.
    FIELD-SYMBOLS <temp117> LIKE LINE OF ls_invoice-t_line.
    DATA temp118 LIKE sy-tabix.
    DATA temp119 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp120 LIKE LINE OF temp119.
    FIELD-SYMBOLS <temp121> LIKE LINE OF ls_invoice-t_vat.
    DATA temp122 LIKE sy-tabix.
    FIELD-SYMBOLS <temp36> LIKE LINE OF ls_invoice-t_vat.
    DATA temp37 LIKE sy-tabix.
    FIELD-SYMBOLS <temp123> LIKE LINE OF ls_invoice-t_vat.
    DATA temp124 LIKE sy-tabix.
    FIELD-SYMBOLS <temp38> LIKE LINE OF ls_invoice-t_vat.
    DATA temp39 LIKE sy-tabix.
    FIELD-SYMBOLS <temp125> LIKE LINE OF ls_invoice-t_vat.
    DATA temp126 LIKE sy-tabix.
    FIELD-SYMBOLS <temp40> LIKE LINE OF ls_invoice-t_vat.
    DATA temp41 LIKE sy-tabix.
    ls_valid = of_category( category = `E` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `E` ).
    ls_invoice = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-E-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-E-02` ).
    CLEAR temp115.
    temp116-charge = abap_false.
    temp116-vat_category = `E`.
    temp116-vat_rate = 0.
    temp116-reason = `Discount`.
    INSERT temp116 INTO TABLE temp115.
    temp116-charge = abap_true.
    temp116-vat_category = `E`.
    temp116-vat_rate = 0.
    temp116-reason = `Freight`.
    INSERT temp116 INTO TABLE temp115.
    ls_invoice-t_allowance_charge = temp115.
    assert_breaks( invoice = ls_invoice rule = `BR-E-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-E-04` ).

    ls_invoice = ls_valid.
    temp118 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp117>.
    sy-tabix = temp118.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp117>-vat_rate = 5.
    CLEAR temp119.
    temp120-charge = abap_false.
    temp120-vat_category = `E`.
    temp120-vat_rate = 5.
    temp120-reason = `Discount`.
    INSERT temp120 INTO TABLE temp119.
    temp120-charge = abap_true.
    temp120-vat_category = `E`.
    temp120-vat_rate = 5.
    temp120-reason = `Freight`.
    INSERT temp120 INTO TABLE temp119.
    ls_invoice-t_allowance_charge = temp119.
    assert_breaks( invoice = ls_invoice rule = `BR-E-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-E-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-E-07` ).

    ls_invoice = ls_valid.
    temp122 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp121>.
    sy-tabix = temp122.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp37 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp121>-taxable_amount = <temp36>-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-E-08` ).

    ls_invoice = ls_valid.
    temp124 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp123>.
    sy-tabix = temp124.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp39 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp38>.
    sy-tabix = temp39.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp123>-tax_amount = <temp38>-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-E-09` ).

    ls_invoice = ls_valid.
    temp126 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp125>.
    sy-tabix = temp126.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp41 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp40>.
    sy-tabix = temp41.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR: <temp125>-exemption_reason, <temp40>-exemption_code.
    assert_breaks( invoice = ls_invoice rule = `BR-E-10` ).

  ENDMETHOD.

  METHOD vat_ae.

    DATA ls_valid TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice LIKE ls_valid.
    DATA temp129 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp130 LIKE LINE OF temp129.
    FIELD-SYMBOLS <temp131> LIKE LINE OF ls_invoice-t_line.
    DATA temp132 LIKE sy-tabix.
    DATA temp133 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp134 LIKE LINE OF temp133.
    FIELD-SYMBOLS <temp135> LIKE LINE OF ls_invoice-t_vat.
    DATA temp136 LIKE sy-tabix.
    FIELD-SYMBOLS <temp42> LIKE LINE OF ls_invoice-t_vat.
    DATA temp43 LIKE sy-tabix.
    FIELD-SYMBOLS <temp137> LIKE LINE OF ls_invoice-t_vat.
    DATA temp138 LIKE sy-tabix.
    FIELD-SYMBOLS <temp44> LIKE LINE OF ls_invoice-t_vat.
    DATA temp45 LIKE sy-tabix.
    FIELD-SYMBOLS <temp139> LIKE LINE OF ls_invoice-t_vat.
    DATA temp140 LIKE sy-tabix.
    FIELD-SYMBOLS <temp46> LIKE LINE OF ls_invoice-t_vat.
    DATA temp47 LIKE sy-tabix.
    ls_valid = of_category( category = `AE` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `AE` ).
    ls_invoice = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-buyer-vat_id, ls_invoice-buyer-legal_id.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-02` ).
    CLEAR temp129.
    temp130-charge = abap_false.
    temp130-vat_category = `AE`.
    temp130-vat_rate = 0.
    temp130-reason = `Discount`.
    INSERT temp130 INTO TABLE temp129.
    temp130-charge = abap_true.
    temp130-vat_category = `AE`.
    temp130-vat_rate = 0.
    temp130-reason = `Freight`.
    INSERT temp130 INTO TABLE temp129.
    ls_invoice-t_allowance_charge = temp129.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AE-04` ).

    ls_invoice = ls_valid.
    temp132 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp131>.
    sy-tabix = temp132.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp131>-vat_rate = 5.
    CLEAR temp133.
    temp134-charge = abap_false.
    temp134-vat_category = `AE`.
    temp134-vat_rate = 5.
    temp134-reason = `Discount`.
    INSERT temp134 INTO TABLE temp133.
    temp134-charge = abap_true.
    temp134-vat_category = `AE`.
    temp134-vat_rate = 5.
    temp134-reason = `Freight`.
    INSERT temp134 INTO TABLE temp133.
    ls_invoice-t_allowance_charge = temp133.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AE-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AE-07` ).

    ls_invoice = ls_valid.
    temp136 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp135>.
    sy-tabix = temp136.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp43 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp42>.
    sy-tabix = temp43.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp135>-taxable_amount = <temp42>-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-08` ).

    ls_invoice = ls_valid.
    temp138 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp137>.
    sy-tabix = temp138.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp45 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp44>.
    sy-tabix = temp45.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp137>-tax_amount = <temp44>-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-09` ).

    ls_invoice = ls_valid.
    temp140 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp139>.
    sy-tabix = temp140.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp47 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp46>.
    sy-tabix = temp47.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR: <temp139>-exemption_reason, <temp46>-exemption_code.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-10` ).

  ENDMETHOD.

  METHOD vat_ic.

    DATA ls_valid TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice LIKE ls_valid.
    DATA temp143 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp144 LIKE LINE OF temp143.
    FIELD-SYMBOLS <temp145> LIKE LINE OF ls_invoice-t_line.
    DATA temp146 LIKE sy-tabix.
    DATA temp147 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp148 LIKE LINE OF temp147.
    FIELD-SYMBOLS <temp149> LIKE LINE OF ls_invoice-t_vat.
    DATA temp150 LIKE sy-tabix.
    FIELD-SYMBOLS <temp48> LIKE LINE OF ls_invoice-t_vat.
    DATA temp49 LIKE sy-tabix.
    FIELD-SYMBOLS <temp151> LIKE LINE OF ls_invoice-t_vat.
    DATA temp152 LIKE sy-tabix.
    FIELD-SYMBOLS <temp50> LIKE LINE OF ls_invoice-t_vat.
    DATA temp51 LIKE sy-tabix.
    FIELD-SYMBOLS <temp153> LIKE LINE OF ls_invoice-t_vat.
    DATA temp154 LIKE sy-tabix.
    FIELD-SYMBOLS <temp52> LIKE LINE OF ls_invoice-t_vat.
    DATA temp53 LIKE sy-tabix.
    ls_valid = of_category( category = `K` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `K` ).
    ls_invoice = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-buyer-vat_id, ls_invoice-buyer-legal_id.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-02` ).
    CLEAR temp143.
    temp144-charge = abap_false.
    temp144-vat_category = `K`.
    temp144-vat_rate = 0.
    temp144-reason = `Discount`.
    INSERT temp144 INTO TABLE temp143.
    temp144-charge = abap_true.
    temp144-vat_category = `K`.
    temp144-vat_rate = 0.
    temp144-reason = `Freight`.
    INSERT temp144 INTO TABLE temp143.
    ls_invoice-t_allowance_charge = temp143.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-IC-04` ).

    ls_invoice = ls_valid.
    temp146 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp145>.
    sy-tabix = temp146.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp145>-vat_rate = 5.
    CLEAR temp147.
    temp148-charge = abap_false.
    temp148-vat_category = `K`.
    temp148-vat_rate = 5.
    temp148-reason = `Discount`.
    INSERT temp148 INTO TABLE temp147.
    temp148-charge = abap_true.
    temp148-vat_category = `K`.
    temp148-vat_rate = 5.
    temp148-reason = `Freight`.
    INSERT temp148 INTO TABLE temp147.
    ls_invoice-t_allowance_charge = temp147.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-IC-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-IC-07` ).

    ls_invoice = ls_valid.
    temp150 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp149>.
    sy-tabix = temp150.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp49 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp48>.
    sy-tabix = temp49.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp149>-taxable_amount = <temp48>-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-08` ).

    ls_invoice = ls_valid.
    temp152 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp151>.
    sy-tabix = temp152.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp51 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp50>.
    sy-tabix = temp51.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp151>-tax_amount = <temp50>-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-09` ).

    ls_invoice = ls_valid.
    temp154 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp153>.
    sy-tabix = temp154.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp53 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp52>.
    sy-tabix = temp53.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR: <temp153>-exemption_reason, <temp52>-exemption_code.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-10` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-delivery-date, ls_invoice-period_start, ls_invoice-period_end.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-11` ).

    ls_invoice = ls_valid.
    CLEAR ls_invoice-delivery-address-country.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-12` ).

  ENDMETHOD.

  METHOD vat_g.

    DATA ls_valid TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice LIKE ls_valid.
    DATA temp157 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp158 LIKE LINE OF temp157.
    FIELD-SYMBOLS <temp159> LIKE LINE OF ls_invoice-t_line.
    DATA temp160 LIKE sy-tabix.
    DATA temp161 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp162 LIKE LINE OF temp161.
    FIELD-SYMBOLS <temp163> LIKE LINE OF ls_invoice-t_vat.
    DATA temp164 LIKE sy-tabix.
    FIELD-SYMBOLS <temp54> LIKE LINE OF ls_invoice-t_vat.
    DATA temp55 LIKE sy-tabix.
    FIELD-SYMBOLS <temp165> LIKE LINE OF ls_invoice-t_vat.
    DATA temp166 LIKE sy-tabix.
    FIELD-SYMBOLS <temp56> LIKE LINE OF ls_invoice-t_vat.
    DATA temp57 LIKE sy-tabix.
    FIELD-SYMBOLS <temp167> LIKE LINE OF ls_invoice-t_vat.
    DATA temp168 LIKE sy-tabix.
    FIELD-SYMBOLS <temp58> LIKE LINE OF ls_invoice-t_vat.
    DATA temp59 LIKE sy-tabix.
    ls_valid = of_category( category = `G` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `G` ).
    ls_invoice = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-G-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-G-02` ).
    CLEAR temp157.
    temp158-charge = abap_false.
    temp158-vat_category = `G`.
    temp158-vat_rate = 0.
    temp158-reason = `Discount`.
    INSERT temp158 INTO TABLE temp157.
    temp158-charge = abap_true.
    temp158-vat_category = `G`.
    temp158-vat_rate = 0.
    temp158-reason = `Freight`.
    INSERT temp158 INTO TABLE temp157.
    ls_invoice-t_allowance_charge = temp157.
    assert_breaks( invoice = ls_invoice rule = `BR-G-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-G-04` ).

    ls_invoice = ls_valid.
    temp160 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp159>.
    sy-tabix = temp160.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp159>-vat_rate = 5.
    CLEAR temp161.
    temp162-charge = abap_false.
    temp162-vat_category = `G`.
    temp162-vat_rate = 5.
    temp162-reason = `Discount`.
    INSERT temp162 INTO TABLE temp161.
    temp162-charge = abap_true.
    temp162-vat_category = `G`.
    temp162-vat_rate = 5.
    temp162-reason = `Freight`.
    INSERT temp162 INTO TABLE temp161.
    ls_invoice-t_allowance_charge = temp161.
    assert_breaks( invoice = ls_invoice rule = `BR-G-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-G-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-G-07` ).

    ls_invoice = ls_valid.
    temp164 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp163>.
    sy-tabix = temp164.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp55 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp54>.
    sy-tabix = temp55.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp163>-taxable_amount = <temp54>-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-G-08` ).

    ls_invoice = ls_valid.
    temp166 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp165>.
    sy-tabix = temp166.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp57 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp56>.
    sy-tabix = temp57.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp165>-tax_amount = <temp56>-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-G-09` ).

    ls_invoice = ls_valid.
    temp168 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp167>.
    sy-tabix = temp168.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp59 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp58>.
    sy-tabix = temp59.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR: <temp167>-exemption_reason, <temp58>-exemption_code.
    assert_breaks( invoice = ls_invoice rule = `BR-G-10` ).

  ENDMETHOD.

  METHOD vat_o.

    DATA ls_valid TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice LIKE ls_valid.
    DATA temp171 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp172 LIKE LINE OF temp171.
    FIELD-SYMBOLS <temp173> LIKE LINE OF ls_invoice-t_line.
    DATA temp174 LIKE sy-tabix.
    DATA temp175 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp176 LIKE LINE OF temp175.
    FIELD-SYMBOLS <temp177> LIKE LINE OF ls_invoice-t_vat.
    DATA temp178 LIKE sy-tabix.
    FIELD-SYMBOLS <temp60> LIKE LINE OF ls_invoice-t_vat.
    DATA temp61 LIKE sy-tabix.
    FIELD-SYMBOLS <temp179> LIKE LINE OF ls_invoice-t_vat.
    DATA temp180 LIKE sy-tabix.
    FIELD-SYMBOLS <temp62> LIKE LINE OF ls_invoice-t_vat.
    DATA temp63 LIKE sy-tabix.
    FIELD-SYMBOLS <temp181> LIKE LINE OF ls_invoice-t_vat.
    DATA temp182 LIKE sy-tabix.
    FIELD-SYMBOLS <temp64> LIKE LINE OF ls_invoice-t_vat.
    DATA temp65 LIKE sy-tabix.
    DATA temp185 TYPE zabapdoc_cl_adoc_einv=>ty_s_vat.
    DATA temp186 TYPE zabapdoc_cl_adoc_einv=>ty_s_line.
    DATA temp187 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp188 LIKE LINE OF temp187.
    ls_valid = of_category( category = `O` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `O` ).
    ls_invoice = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-O-01` ).

    ls_invoice = ls_valid.
    ls_invoice-seller-vat_id = `DE123456789`.
    assert_breaks( invoice = ls_invoice rule = `BR-O-02` ).
    CLEAR temp171.
    temp172-charge = abap_false.
    temp172-vat_category = `O`.
    temp172-vat_rate = 0.
    temp172-reason = `Discount`.
    INSERT temp172 INTO TABLE temp171.
    temp172-charge = abap_true.
    temp172-vat_category = `O`.
    temp172-vat_rate = 0.
    temp172-reason = `Freight`.
    INSERT temp172 INTO TABLE temp171.
    ls_invoice-t_allowance_charge = temp171.
    assert_breaks( invoice = ls_invoice rule = `BR-O-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-04` ).

    ls_invoice = ls_valid.
    temp174 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp173>.
    sy-tabix = temp174.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp173>-vat_rate = 5.
    CLEAR temp175.
    temp176-charge = abap_false.
    temp176-vat_category = `O`.
    temp176-vat_rate = 5.
    temp176-reason = `Discount`.
    INSERT temp176 INTO TABLE temp175.
    temp176-charge = abap_true.
    temp176-vat_category = `O`.
    temp176-vat_rate = 5.
    temp176-reason = `Freight`.
    INSERT temp176 INTO TABLE temp175.
    ls_invoice-t_allowance_charge = temp175.
    assert_breaks( invoice = ls_invoice rule = `BR-O-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-07` ).

    ls_invoice = ls_valid.
    temp178 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp177>.
    sy-tabix = temp178.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp61 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp60>.
    sy-tabix = temp61.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp177>-taxable_amount = <temp60>-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-O-08` ).

    ls_invoice = ls_valid.
    temp180 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp179>.
    sy-tabix = temp180.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp63 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp62>.
    sy-tabix = temp63.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp179>-tax_amount = <temp62>-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-O-09` ).

    ls_invoice = ls_valid.
    temp182 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp181>.
    sy-tabix = temp182.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp65 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp64>.
    sy-tabix = temp65.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CLEAR: <temp181>-exemption_reason, <temp64>-exemption_code.
    assert_breaks( invoice = ls_invoice rule = `BR-O-10` ).

    ls_invoice = ls_valid.
    CLEAR temp185.
    temp185-category = `S`.
    temp185-rate = 19.
    INSERT temp185 INTO TABLE ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-O-11` ).

    ls_invoice = ls_valid.
    CLEAR temp186.
    temp186-id = `2`.
    temp186-name = `Pump`.
    temp186-quantity = 1.
    temp186-unit = `C62`.
    temp186-vat_category = `S`.
    temp186-vat_rate = 19.
    INSERT temp186
           INTO TABLE ls_invoice-t_line.
    assert_breaks( invoice = ls_invoice rule = `BR-O-12` ).

    ls_invoice = ls_valid.
    CLEAR temp187.
    temp188-charge = abap_false.
    temp188-vat_category = `S`.
    temp188-vat_rate = 19.
    temp188-reason = `Discount`.
    INSERT temp188 INTO TABLE temp187.
    temp188-charge = abap_true.
    temp188-vat_category = `S`.
    temp188-vat_rate = 19.
    temp188-reason = `Freight`.
    INSERT temp188 INTO TABLE temp187.
    ls_invoice-t_allowance_charge = temp187.
    assert_breaks( invoice = ls_invoice rule = `BR-O-13` ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-14` ).

  ENDMETHOD.

  METHOD vat_af.

    DATA ls_valid TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice LIKE ls_valid.
    DATA temp189 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp190 LIKE LINE OF temp189.
    FIELD-SYMBOLS <temp191> LIKE LINE OF ls_invoice-t_line.
    DATA temp192 LIKE sy-tabix.
    DATA temp193 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp194 LIKE LINE OF temp193.
    FIELD-SYMBOLS <temp195> LIKE LINE OF ls_invoice-t_vat.
    DATA temp196 LIKE sy-tabix.
    FIELD-SYMBOLS <temp66> LIKE LINE OF ls_invoice-t_vat.
    DATA temp67 LIKE sy-tabix.
    FIELD-SYMBOLS <temp197> LIKE LINE OF ls_invoice-t_vat.
    DATA temp198 LIKE sy-tabix.
    FIELD-SYMBOLS <temp68> LIKE LINE OF ls_invoice-t_vat.
    DATA temp69 LIKE sy-tabix.
    FIELD-SYMBOLS <temp199> LIKE LINE OF ls_invoice-t_vat.
    DATA temp200 LIKE sy-tabix.
    ls_valid = of_category( category = `L` rate = 7 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `L` ).
    ls_invoice = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-02` ).
    CLEAR temp189.
    temp190-charge = abap_false.
    temp190-vat_category = `L`.
    temp190-vat_rate = 7.
    temp190-reason = `Discount`.
    INSERT temp190 INTO TABLE temp189.
    temp190-charge = abap_true.
    temp190-vat_category = `L`.
    temp190-vat_rate = 7.
    temp190-reason = `Freight`.
    INSERT temp190 INTO TABLE temp189.
    ls_invoice-t_allowance_charge = temp189.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AF-04` ).

    ls_invoice = ls_valid.
    temp192 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp191>.
    sy-tabix = temp192.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp191>-vat_rate = -1.
    CLEAR temp193.
    temp194-charge = abap_false.
    temp194-vat_category = `L`.
    temp194-vat_rate = -1.
    temp194-reason = `Discount`.
    INSERT temp194 INTO TABLE temp193.
    temp194-charge = abap_true.
    temp194-vat_category = `L`.
    temp194-vat_rate = -1.
    temp194-reason = `Freight`.
    INSERT temp194 INTO TABLE temp193.
    ls_invoice-t_allowance_charge = temp193.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AF-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AF-07` ).

    ls_invoice = ls_valid.
    temp196 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp195>.
    sy-tabix = temp196.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp67 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp66>.
    sy-tabix = temp67.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp195>-taxable_amount = <temp66>-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-08` ).

    ls_invoice = ls_valid.
    temp198 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp197>.
    sy-tabix = temp198.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp69 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp68>.
    sy-tabix = temp69.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp197>-tax_amount = <temp68>-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-09` ).

    ls_invoice = ls_valid.
    temp200 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp199>.
    sy-tabix = temp200.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp199>-exemption_reason = `Exempt`.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-10` ).

  ENDMETHOD.

  METHOD vat_ag.

    DATA ls_valid TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice LIKE ls_valid.
    DATA temp201 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp202 LIKE LINE OF temp201.
    FIELD-SYMBOLS <temp203> LIKE LINE OF ls_invoice-t_line.
    DATA temp204 LIKE sy-tabix.
    DATA temp205 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp206 LIKE LINE OF temp205.
    FIELD-SYMBOLS <temp207> LIKE LINE OF ls_invoice-t_vat.
    DATA temp208 LIKE sy-tabix.
    FIELD-SYMBOLS <temp70> LIKE LINE OF ls_invoice-t_vat.
    DATA temp71 LIKE sy-tabix.
    FIELD-SYMBOLS <temp209> LIKE LINE OF ls_invoice-t_vat.
    DATA temp210 LIKE sy-tabix.
    FIELD-SYMBOLS <temp72> LIKE LINE OF ls_invoice-t_vat.
    DATA temp73 LIKE sy-tabix.
    FIELD-SYMBOLS <temp211> LIKE LINE OF ls_invoice-t_vat.
    DATA temp212 LIKE sy-tabix.
    ls_valid = of_category( category = `M` rate = 7 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `M` ).
    ls_invoice = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-02` ).
    CLEAR temp201.
    temp202-charge = abap_false.
    temp202-vat_category = `M`.
    temp202-vat_rate = 7.
    temp202-reason = `Discount`.
    INSERT temp202 INTO TABLE temp201.
    temp202-charge = abap_true.
    temp202-vat_category = `M`.
    temp202-vat_rate = 7.
    temp202-reason = `Freight`.
    INSERT temp202 INTO TABLE temp201.
    ls_invoice-t_allowance_charge = temp201.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AG-04` ).

    ls_invoice = ls_valid.
    temp204 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp203>.
    sy-tabix = temp204.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp203>-vat_rate = -1.
    CLEAR temp205.
    temp206-charge = abap_false.
    temp206-vat_category = `M`.
    temp206-vat_rate = -1.
    temp206-reason = `Discount`.
    INSERT temp206 INTO TABLE temp205.
    temp206-charge = abap_true.
    temp206-vat_category = `M`.
    temp206-vat_rate = -1.
    temp206-reason = `Freight`.
    INSERT temp206 INTO TABLE temp205.
    ls_invoice-t_allowance_charge = temp205.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AG-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AG-07` ).

    ls_invoice = ls_valid.
    temp208 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp207>.
    sy-tabix = temp208.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp71 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp70>.
    sy-tabix = temp71.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp207>-taxable_amount = <temp70>-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-08` ).

    ls_invoice = ls_valid.
    temp210 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp209>.
    sy-tabix = temp210.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp73 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp72>.
    sy-tabix = temp73.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp209>-tax_amount = <temp72>-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-09` ).

    ls_invoice = ls_valid.
    temp212 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp211>.
    sy-tabix = temp212.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp211>-exemption_reason = `Exempt`.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-10` ).

  ENDMETHOD.

  METHOD vat_b.

    DATA ls_valid TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice LIKE ls_valid.
    DATA temp213 TYPE zabapdoc_cl_adoc_einv=>ty_s_line.
    ls_valid = of_category( category = `B` rate = 22 ).
    ls_valid-seller-address-country = `IT`.
    ls_valid-buyer-address-country = `IT`.
    ls_valid-seller-vat_id = `IT12345678901`.
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `B` ).

    ls_invoice = ls_valid.
    ls_invoice-buyer-address-country = `DE`.
    assert_breaks( invoice = ls_invoice rule = `BR-B-01` ).

    ls_invoice = ls_valid.
    CLEAR temp213.
    temp213-id = `2`.
    temp213-name = `Pump`.
    temp213-quantity = 1.
    temp213-unit = `C62`.
    temp213-vat_category = `S`.
    temp213-vat_rate = 22.
    INSERT temp213
           INTO TABLE ls_invoice-t_line.
    assert_breaks( invoice = ls_invoice rule = `BR-B-02` ).

  ENDMETHOD.

  METHOD graded.

    " a tax amount less than one unit off: a warning, one unit or more: an error
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp214> LIKE LINE OF ls_invoice-t_vat.
    DATA temp215 LIKE sy-tabix.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    FIELD-SYMBOLS <temp216> LIKE LINE OF lt_finding.
    DATA temp217 LIKE sy-tabix.
    FIELD-SYMBOLS <temp218> LIKE LINE OF lt_finding.
    DATA temp219 LIKE sy-tabix.
    FIELD-SYMBOLS <temp220> LIKE LINE OF ls_invoice-t_vat.
    DATA temp221 LIKE sy-tabix.
    FIELD-SYMBOLS <temp222> LIKE LINE OF lt_finding.
    DATA temp223 LIKE sy-tabix.
    FIELD-SYMBOLS <temp224> LIKE LINE OF lt_finding.
    DATA temp225 LIKE sy-tabix.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 LIKE sy-subrc.
    ls_invoice = valid( ).
    temp215 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp214>.
    sy-tabix = temp215.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp214>-tax_amount = `228.01`.
    ls_invoice-totals-vat_total = `228.01`.
    ls_invoice-totals-gross_total = `1428.01`.
    ls_invoice-totals-due = `1428.01`.
    lt_finding = zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ).
    temp217 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-CO-17` ASSIGNING <temp216>.
    sy-tabix = temp217.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = <temp216>-severity ).
    temp219 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-S-09` ASSIGNING <temp218>.
    sy-tabix = temp219.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = <temp218>-severity ).

    temp221 = sy-tabix.
    READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp220>.
    sy-tabix = temp221.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp220>-tax_amount = `229.00`.
    lt_finding = zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ).
    temp223 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-CO-17` ASSIGNING <temp222>.
    sy-tabix = temp223.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                        act = <temp222>-severity ).

    " BR-CO-25 is a warning
    ls_invoice = valid( ).
    CLEAR: ls_invoice-due_date, ls_invoice-payment-terms.
    lt_finding = zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ).
    temp225 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-CO-25` ASSIGNING <temp224>.
    sy-tabix = temp225.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = <temp224>-severity ).

    " a remittance information alone is no payment instruction (BR-49)
    ls_invoice = valid( ).
    CLEAR ls_invoice-payment.
    ls_invoice-payment-remittance = `RE-2027-0001`.
    ls_invoice-payment-terms = `30 days net`.
    lt_finding = zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ).
    READ TABLE lt_finding WITH KEY rule = `BR-49` TRANSPORTING NO FIELDS.
    temp3 = sy-subrc.
    temp2 = boolc( temp3 = 0 ).
    cl_abap_unit_assert=>assert_false( temp2 ).

  ENDMETHOD.

  METHOD single_breakdown_row.

    " a category with one rate only has exactly one row in the VAT breakdown
    DATA temp226 TYPE string_table.
    DATA lt_category LIKE temp226.
    DATA lv_category LIKE LINE OF lt_category.
      DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
      DATA ls_vat TYPE zabapdoc_cl_adoc_einv=>ty_s_vat.
      FIELD-SYMBOLS <temp74> LIKE LINE OF ls_invoice-t_vat.
      DATA temp75 LIKE sy-tabix.
      DATA temp228 TYPE string.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 LIKE sy-subrc.
    CLEAR temp226.
    INSERT `Z` INTO TABLE temp226.
    INSERT `E` INTO TABLE temp226.
    INSERT `AE` INTO TABLE temp226.
    INSERT `K` INTO TABLE temp226.
    INSERT `G` INTO TABLE temp226.
    INSERT `O` INTO TABLE temp226.
    lt_category = temp226.
    LOOP AT lt_category INTO lv_category.
      ls_invoice = of_category( category = lv_category
                                      rate     = 0 ).
      temp75 = sy-tabix.
      READ TABLE ls_invoice-t_vat INDEX 1 ASSIGNING <temp74>.
      sy-tabix = temp75.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_vat = <temp74>.
      INSERT ls_vat INTO TABLE ls_invoice-t_vat.
      IF lv_category = `K`.
        temp228 = `IC`.
      ELSE.
        temp228 = lv_category.
      ENDIF.
      assert_breaks( invoice = ls_invoice
                     rule    = |BR-{ temp228 }-01| ).
    ENDLOOP.

    " S has one row per rate
    ls_invoice = valid( ).
    CLEAR ls_vat.
    ls_vat-category = `S`.
    ls_vat-rate = 7.
    INSERT ls_vat INTO TABLE ls_invoice-t_vat.
    lt_finding = zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ).
    READ TABLE lt_finding WITH KEY rule = `BR-S-01` TRANSPORTING NO FIELDS.
    temp4 = sy-subrc.
    temp3 = boolc( temp4 = 0 ).
    cl_abap_unit_assert=>assert_false( temp3 ).

  ENDMETHOD.

ENDCLASS.
