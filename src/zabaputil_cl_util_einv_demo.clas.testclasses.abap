CLASS ltcl_demo DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS amounts         FOR TESTING.
    METHODS breaks_no_rule  FOR TESTING.
    METHODS every_profile   FOR TESTING.

ENDCLASS.


CLASS ltcl_demo IMPLEMENTATION.

  METHOD amounts.

    DATA(ls_invoice) = zabaputil_cl_util_einv_demo=>invoice( ).

    " 900.00 + 255.00 + 24.90 lines, less 18.00, plus 15.00; VAT 19 % of 1152.00, 7 % of 24.90
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabaputil_cl_util_einv=>ty_s_totals(
                                                  line_total = `1179.90` allowance_total = `18.00`
                                                  charge_total = `15.00` net_total = `1176.90`
                                                  vat_total = `220.62` gross_total = `1397.52` due = `1397.52` )
                                        act = ls_invoice-totals ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_invoice-t_vat ) ).

  ENDMETHOD.

  METHOD breaks_no_rule.

    DATA(ls_invoice) = zabaputil_cl_util_einv_demo=>invoice( ).

    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_einv=>validate_invoice(
                                             invoice = ls_invoice
                                             profile = zabaputil_cl_util_einv=>profiles-xrechnung ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_einv=>validate_invoice(
                                             invoice = ls_invoice
                                             profile = zabaputil_cl_util_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD every_profile.

    DATA(ls_invoice) = zabaputil_cl_util_einv_demo=>invoice( ).

    " written in each profile and syntax and validated as read: no error
    DATA(lt_profile) = VALUE string_table( ( zabaputil_cl_util_einv=>profiles-en16931 )
                                           ( zabaputil_cl_util_einv=>profiles-xrechnung )
                                           ( zabaputil_cl_util_einv=>profiles-minimum )
                                           ( zabaputil_cl_util_einv=>profiles-basic_wl )
                                           ( zabaputil_cl_util_einv=>profiles-basic )
                                           ( zabaputil_cl_util_einv=>profiles-extended ) ).
    LOOP AT lt_profile INTO DATA(lv_profile).
      DATA(lt_finding) = zabaputil_cl_util_einv=>validate( zabaputil_cl_util_einv=>write( invoice = ls_invoice
                                                                                          profile = lv_profile ) ).
      cl_abap_unit_assert=>assert_false( act = xsdbool( line_exists( lt_finding[ severity = zabaputil_cl_util_einv=>severity-error ] ) )
                                         msg = lv_profile ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_einv=>validate( zabaputil_cl_util_einv=>write(
                                             invoice = ls_invoice
                                             syntax  = zabaputil_cl_util_einv=>syntaxes-ubl
                                             profile = zabaputil_cl_util_einv=>profiles-xrechnung ) ) ).

  ENDMETHOD.

ENDCLASS.
