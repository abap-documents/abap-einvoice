CLASS ltcl_demo DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS amounts         FOR TESTING.
    METHODS breaks_no_rule  FOR TESTING.
    METHODS every_profile   FOR TESTING.

ENDCLASS.


CLASS ltcl_demo IMPLEMENTATION.

  METHOD amounts.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp1 TYPE zabapdoc_cl_adoc_einv=>ty_s_totals.
    ls_invoice = zabapdoc_cl_adoc_einv_demo=>invoice( ).

    " 900.00 + 255.00 + 24.90 lines, less 18.00, plus 15.00; VAT 19 % of 1152.00, 7 % of 24.90
    CLEAR temp1.
    temp1-line_total = `1179.90`.
    temp1-allowance_total = `18.00`.
    temp1-charge_total = `15.00`.
    temp1-net_total = `1176.90`.
    temp1-vat_total = `220.62`.
    temp1-gross_total = `1397.52`.
    temp1-due = `1397.52`.
    cl_abap_unit_assert=>assert_equals( exp = temp1
                                        act = ls_invoice-totals ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_invoice-t_vat ) ).

  ENDMETHOD.

  METHOD breaks_no_rule.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = zabapdoc_cl_adoc_einv_demo=>invoice( ).

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate_invoice(
                                             invoice = ls_invoice
                                             profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate_invoice(
                                             invoice = ls_invoice
                                             profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD every_profile.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp2 TYPE string_table.
    DATA lt_profile LIKE temp2.
    DATA lv_profile LIKE LINE OF lt_profile.
      DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
      DATA temp1 TYPE xsdboolean.
      DATA temp3 LIKE sy-subrc.
    ls_invoice = zabapdoc_cl_adoc_einv_demo=>invoice( ).

    " written in each profile and syntax and validated as read: no error
    CLEAR temp2.
    INSERT zabapdoc_cl_adoc_einv=>profiles-en16931 INTO TABLE temp2.
    INSERT zabapdoc_cl_adoc_einv=>profiles-xrechnung INTO TABLE temp2.
    INSERT zabapdoc_cl_adoc_einv=>profiles-minimum INTO TABLE temp2.
    INSERT zabapdoc_cl_adoc_einv=>profiles-basic_wl INTO TABLE temp2.
    INSERT zabapdoc_cl_adoc_einv=>profiles-basic INTO TABLE temp2.
    INSERT zabapdoc_cl_adoc_einv=>profiles-extended INTO TABLE temp2.
    lt_profile = temp2.
    LOOP AT lt_profile INTO lv_profile.
      lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                                                          profile = lv_profile ) ).
      READ TABLE lt_finding WITH KEY severity = zabapdoc_cl_adoc_einv=>severity-error TRANSPORTING NO FIELDS.
      temp3 = sy-subrc.
      temp1 = boolc( temp3 = 0 ).
      cl_abap_unit_assert=>assert_false( act = temp1
                                         msg = lv_profile ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                             invoice = ls_invoice
                                             syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                             profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ) ).

  ENDMETHOD.

ENDCLASS.
