"! The rules of XRechnung: an invoice that breaks none, and for every rule one that
"! breaks it
CLASS ltcl_rule_de DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS valid_breaks_none FOR TESTING.
    METHODS parties           FOR TESTING.
    METHODS document          FOR TESTING.
    METHODS payment_terms     FOR TESTING.
    METHODS payment_means     FOR TESTING.
    METHODS direct_debit      FOR TESTING.
    METHODS allowances        FOR TESTING.
    METHODS line_rules        FOR TESTING.
    METHODS severities        FOR TESTING.

    "! An invoice XRechnung accepts
    CLASS-METHODS valid
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! The invoice breaks the rule - and that rule is reported
    CLASS-METHODS assert_breaks
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        rule    TYPE string.

ENDCLASS.


CLASS ltcl_rule_de IMPLEMENTATION.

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
    result-specification_id = zabapdoc_cl_adoc_einv_rule_de=>specification_id.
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
    lt_finding = zabapdoc_cl_adoc_einv_rule_de=>check( invoice ).
    READ TABLE lt_finding WITH KEY rule = rule TRANSPORTING NO FIELDS.
    temp2 = sy-subrc.
    temp1 = boolc( temp2 = 0 ).
    cl_abap_unit_assert=>assert_true( act = temp1
                                      msg = |{ rule } is not reported| ).

  ENDMETHOD.

  METHOD valid_breaks_none.

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule_de=>check( valid( ) ) ).
    " nor of the rules of EN 16931
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule=>check( valid( ) ) ).

  ENDMETHOD.

  METHOD parties.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp1 TYPE string_table.
    DATA lt_email LIKE temp1.
    DATA lv_email LIKE LINE OF lt_email.
    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-contact.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-2` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-5` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-6` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-7` ).

    ls_invoice = valid( ).
    CLEAR: ls_invoice-seller-address-city, ls_invoice-seller-address-post_code,
           ls_invoice-buyer-address-city, ls_invoice-buyer-address-post_code.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-3` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-4` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-8` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-9` ).

    ls_invoice = valid( ).
    ls_invoice-delivery-address-country = `DE`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-10` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-11` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-vat_id.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-16` ).

    ls_invoice = valid( ).
    ls_invoice-seller-contact-phone = `+49 ext`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-27` ).

    ls_invoice = valid( ).
    CLEAR temp1.
    INSERT `ar.acme.example` INTO TABLE temp1.
    INSERT `ar@acme` INTO TABLE temp1.
    INSERT `a b@acme.example` INTO TABLE temp1.
    INSERT `ar@@acme.example` INTO TABLE temp1.
    INSERT `ar@acme..example` INTO TABLE temp1.
    INSERT `@acme.example` INTO TABLE temp1.
    lt_email = temp1.
    LOOP AT lt_email INTO lv_email.
      ls_invoice-seller-contact-email = lv_email.
      assert_breaks( invoice = ls_invoice rule = `BR-DE-28` ).
    ENDLOOP.

    ls_invoice = valid( ).
    CLEAR: ls_invoice-seller-electronic_address, ls_invoice-buyer-electronic_address.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R010` ).
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R020` ).

  ENDMETHOD.

  METHOD document.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp3 TYPE zabapdoc_cl_adoc_einv=>ty_t_attachment.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 TYPE zabapdoc_cl_adoc_einv=>ty_t_attachment.
    DATA temp6 LIKE LINE OF temp5.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_finding.
    DATA temp8 LIKE sy-tabix.
    DATA temp9 TYPE zabapdoc_cl_adoc_einv=>ty_t_attachment.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp11 TYPE zabapdoc_cl_adoc_einv=>ty_t_attachment.
    DATA temp12 LIKE LINE OF temp11.
    ls_invoice = valid( ).
    CLEAR ls_invoice-buyer_reference.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-15` ).

    ls_invoice = valid( ).
    ls_invoice-type_code = `383`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-17` ).

    ls_invoice = valid( ).
    ls_invoice-specification_id = `urn:cen.eu:en16931:2017`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-21` ).

    ls_invoice = valid( ).
    CLEAR temp3.
    temp4-id = `1`.
    temp4-filename = `a.pdf`.
    INSERT temp4 INTO TABLE temp3.
    temp4-id = `2`.
    temp4-filename = `a.pdf`.
    INSERT temp4 INTO TABLE temp3.
    ls_invoice-t_attachment = temp3.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-22` ).
    " the path names the attachment that repeats the name
    CLEAR temp5.
    temp6-id = `1`.
    temp6-filename = `b.pdf`.
    INSERT temp6 INTO TABLE temp5.
    temp6-id = `2`.
    temp6-filename = `a.pdf`.
    INSERT temp6 INTO TABLE temp5.
    temp6-id = `3`.
    temp6-filename = `b.pdf`.
    INSERT temp6 INTO TABLE temp5.
    ls_invoice-t_attachment = temp5.
    lt_finding = zabapdoc_cl_adoc_einv_rule_de=>check( ls_invoice ).
    temp8 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-DE-22` ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `T_ATTACHMENT[3]-FILENAME`
                                        act = <temp7>-path ).

    ls_invoice = valid( ).
    ls_invoice-type_code = `384`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-26` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-delivery-date.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-TMP-32` ).

    ls_invoice = valid( ).
    CLEAR temp9.
    temp10-id = `1`.
    temp10-uri = `www.acme.example/ts.pdf`.
    INSERT temp10 INTO TABLE temp9.
    ls_invoice-t_attachment = temp9.
    assert_breaks( invoice = ls_invoice rule = `BR-TMP-2` ).
    CLEAR temp11.
    temp12-id = `1`.
    temp12-uri = `https://acme.example/ts.pdf`.
    INSERT temp12 INTO TABLE temp11.
    ls_invoice-t_attachment = temp11.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule_de=>check( ls_invoice ) ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-business_process.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R001` ).

    ls_invoice = valid( ).
    ls_invoice-tax_currency = `EUR`.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R005` ).

    ls_invoice = valid( ).
    ls_invoice-tax_currency = `USD`.
    ls_invoice-totals-vat_total_tax_currency = -1.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R055` ).

  ENDMETHOD.

  METHOD payment_terms.

    " discount lines of the form XRechnung gives, the terms ending with a line feed
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp13 TYPE string_table.
    DATA temp5 LIKE LINE OF temp13.
    DATA temp6 LIKE LINE OF temp13.
    DATA temp7 LIKE LINE OF temp13.
    DATA temp8 LIKE LINE OF temp13.
    DATA lt_terms LIKE temp13.
    DATA lv_terms LIKE LINE OF lt_terms.
    ls_invoice = valid( ).
    ls_invoice-payment-terms = |#SKONTO#TAGE=14#PROZENT=2.00#\n#SKONTO#TAGE=7#PROZENT=3.00#BASISBETRAG=-12.50#\n|.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule_de=>check( ls_invoice ) ).

    CLEAR temp13.
    temp5 = |#SKONTO#TAGE=14#PROZENT=2#\n|.
    INSERT temp5 INTO TABLE temp13.
    temp6 = |#SKONTO#TAGE=X#PROZENT=2.00#\n|.
    INSERT temp6 INTO TABLE temp13.
    temp7 = |#RABATT#TAGE=14#PROZENT=2.00#\n|.
    INSERT temp7 INTO TABLE temp13.
    temp8 = |#SKONTO#TAGE=14#PROZENT=2.00#|.
    INSERT temp8 INTO TABLE temp13.
    lt_terms = temp13.
    LOOP AT lt_terms INTO lv_terms.
      ls_invoice-payment-terms = lv_terms.
      assert_breaks( invoice = ls_invoice rule = `BR-DE-18` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD payment_means.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp15 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp16 LIKE LINE OF temp15.
    ls_invoice = valid( ).
    CLEAR ls_invoice-payment-means_code.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-1` ).

    ls_invoice = valid( ).
    CLEAR temp15.
    temp16-id = `DE00100000000123456789`.
    INSERT temp16 INTO TABLE temp15.
    ls_invoice-payment-t_account = temp15.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-19` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-payment-t_account.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-23-a` ).

    ls_invoice = valid( ).
    ls_invoice-payment-card-number = `1234`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-23-b` ).

    ls_invoice = valid( ).
    ls_invoice-payment-means_code = `48`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-24-a` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-24-b` ).

    ls_invoice-payment-means_code = `59`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-25-a` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-25-b` ).
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R061` ).

  ENDMETHOD.

  METHOD direct_debit.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_broken LIKE ls_invoice.
    ls_invoice = valid( ).
    CLEAR ls_invoice-payment.
    ls_invoice-payment-means_code = `59`.
    CLEAR ls_invoice-payment-mandate.
    ls_invoice-payment-mandate-id = `MANDATE-1`.
    ls_invoice-payment-mandate-creditor_id = `DE98ZZZ09999999999`.
    ls_invoice-payment-mandate-debited_account = `DE02500105170137075030`.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule_de=>check( ls_invoice ) ).

    ls_broken = ls_invoice.
    ls_broken-payment-mandate-debited_account = `DE00500105170137075030`.
    assert_breaks( invoice = ls_broken rule = `BR-DE-20` ).

    ls_broken = ls_invoice.
    CLEAR ls_broken-payment-mandate-creditor_id.
    assert_breaks( invoice = ls_broken rule = `BR-DE-30` ).

    ls_broken = ls_invoice.
    CLEAR ls_broken-payment-mandate-debited_account.
    assert_breaks( invoice = ls_broken rule = `BR-DE-31` ).

  ENDMETHOD.

  METHOD allowances.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp17 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp18 LIKE LINE OF temp17.
    DATA temp19 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp20 LIKE LINE OF temp19.
    DATA temp21 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp22 LIKE LINE OF temp21.
    ls_invoice = valid( ).
    CLEAR temp17.
    temp18-charge = abap_false.
    temp18-amount = `10.00`.
    temp18-base_amount = `1200.00`.
    temp18-percent = 1.
    temp18-vat_category = `S`.
    temp18-vat_rate = 19.
    temp18-reason = `Discount`.
    INSERT temp18 INTO TABLE temp17.
    ls_invoice-t_allowance_charge = temp17.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R040` ).

    CLEAR temp19.
    temp20-charge = abap_false.
    temp20-amount = `10.00`.
    temp20-percent = 1.
    temp20-vat_category = `S`.
    temp20-vat_rate = 19.
    temp20-reason = `Discount`.
    INSERT temp20 INTO TABLE temp19.
    ls_invoice-t_allowance_charge = temp19.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R041` ).

    CLEAR temp21.
    temp22-charge = abap_false.
    temp22-amount = `10.00`.
    temp22-base_amount = `1000.00`.
    temp22-vat_category = `S`.
    temp22-vat_rate = 19.
    temp22-reason = `Discount`.
    INSERT temp22 INTO TABLE temp21.
    ls_invoice-t_allowance_charge = temp21.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R042` ).

  ENDMETHOD.

  METHOD line_rules.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp23> LIKE LINE OF ls_invoice-t_line.
    DATA temp24 LIKE sy-tabix.
    FIELD-SYMBOLS <temp25> LIKE LINE OF ls_invoice-t_line.
    DATA temp26 LIKE sy-tabix.
    FIELD-SYMBOLS <temp27> LIKE LINE OF ls_invoice-t_line.
    DATA temp28 LIKE sy-tabix.
    FIELD-SYMBOLS <temp29> LIKE LINE OF ls_invoice-t_line.
    DATA temp30 LIKE sy-tabix.
    FIELD-SYMBOLS <temp31> LIKE LINE OF ls_invoice-t_line.
    DATA temp32 LIKE sy-tabix.
    FIELD-SYMBOLS <temp33> LIKE LINE OF ls_invoice-t_line.
    DATA temp34 LIKE sy-tabix.
    FIELD-SYMBOLS <temp35> LIKE LINE OF ls_invoice-t_line.
    DATA temp36 LIKE sy-tabix.
    FIELD-SYMBOLS <temp37> LIKE LINE OF ls_invoice-t_line.
    DATA temp38 LIKE sy-tabix.
    ls_invoice = valid( ).
    temp24 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp23>-gross_price = `110.00`.
    temp26 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp25>.
    sy-tabix = temp26.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp25>-price_discount = `5.00`.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R046` ).

    ls_invoice = valid( ).
    ls_invoice-period_start = `20270101`.
    ls_invoice-period_end = `20270131`.
    temp28 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp27>.
    sy-tabix = temp28.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp27>-period_start = `20261231`.
    temp30 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp29>.
    sy-tabix = temp30.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp29>-period_end = `20270201`.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R110` ).
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R111` ).

    ls_invoice = valid( ).
    temp32 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp31>.
    sy-tabix = temp32.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp31>-net_amount = `1100.00`.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R120` ).

    ls_invoice = valid( ).
    temp34 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp33>.
    sy-tabix = temp34.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp33>-price_base_quantity = -1.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R121` ).

    ls_invoice = valid( ).
    temp36 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp35>.
    sy-tabix = temp36.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp35>-price_base_quantity = 1.
    temp38 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp37>.
    sy-tabix = temp38.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp37>-price_base_unit = `H87`.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R130` ).

  ENDMETHOD.

  METHOD severities.

    " as XRechnung grades them: BR-DE-17 a warning, BR-DE-15 an error
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    FIELD-SYMBOLS <temp39> LIKE LINE OF lt_finding.
    DATA temp40 LIKE sy-tabix.
    FIELD-SYMBOLS <temp41> LIKE LINE OF lt_finding.
    DATA temp42 LIKE sy-tabix.
    ls_invoice = valid( ).
    ls_invoice-type_code = `383`.
    CLEAR ls_invoice-buyer_reference.
    lt_finding = zabapdoc_cl_adoc_einv_rule_de=>check( ls_invoice ).

    temp40 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-DE-17` ASSIGNING <temp39>.
    sy-tabix = temp40.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = <temp39>-severity ).
    temp42 = sy-tabix.
    READ TABLE lt_finding WITH KEY rule = `BR-DE-15` ASSIGNING <temp41>.
    sy-tabix = temp42.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                        act = <temp41>-severity ).

  ENDMETHOD.

ENDCLASS.
