CLASS ltcl_code DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS exists_every_list   FOR TESTING.
    METHODS exists_not_in_list  FOR TESTING.
    METHODS exists_case         FOR TESTING.
    METHODS exists_unknown_list FOR TESTING.

ENDCLASS.


CLASS ltcl_code IMPLEMENTATION.

  METHOD exists_every_list.

    DATA(lt_case) = VALUE string_table(
      ( |{ zabaputil_cl_util_einv_code=>list-currency } EUR| )
      ( |{ zabaputil_cl_util_einv_code=>list-currency } CHF| )
      ( |{ zabaputil_cl_util_einv_code=>list-country } DE| )
      ( |{ zabaputil_cl_util_einv_code=>list-country } FR| )
      ( |{ zabaputil_cl_util_einv_code=>list-unit } C62| )
      ( |{ zabaputil_cl_util_einv_code=>list-unit } H87| )
      ( |{ zabaputil_cl_util_einv_code=>list-unit } XPP| )
      ( |{ zabaputil_cl_util_einv_code=>list-vat_category } S| )
      ( |{ zabaputil_cl_util_einv_code=>list-vat_category } AE| )
      ( |{ zabaputil_cl_util_einv_code=>list-document_type } 380| )
      ( |{ zabaputil_cl_util_einv_code=>list-document_type } 381| )
      ( |{ zabaputil_cl_util_einv_code=>list-payment_means } 58| )
      ( |{ zabaputil_cl_util_einv_code=>list-payment_means } 59| )
      ( |{ zabaputil_cl_util_einv_code=>list-electronic_address_scheme } EM| )
      ( |{ zabaputil_cl_util_einv_code=>list-electronic_address_scheme } 0088| )
      ( |{ zabaputil_cl_util_einv_code=>list-allowance_reason } 95| )
      ( |{ zabaputil_cl_util_einv_code=>list-charge_reason } FC| ) ).

    LOOP AT lt_case INTO DATA(lv_case).
      SPLIT lv_case AT ` ` INTO DATA(lv_list) DATA(lv_code).
      cl_abap_unit_assert=>assert_true( act = zabaputil_cl_util_einv_code=>exists( list = lv_list
                                                                                    code = lv_code )
                                        msg = lv_case ).
    ENDLOOP.

  ENDMETHOD.

  METHOD exists_not_in_list.

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_einv_code=>exists(
                                         list = zabaputil_cl_util_einv_code=>list-currency
                                         code = `XXY` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_einv_code=>exists(
                                         list = zabaputil_cl_util_einv_code=>list-country
                                         code = `ZZ` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_einv_code=>exists(
                                         list = zabaputil_cl_util_einv_code=>list-vat_category
                                         code = `X` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_einv_code=>exists(
                                         list = zabaputil_cl_util_einv_code=>list-document_type
                                         code = `999` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_einv_code=>exists(
                                         list = zabaputil_cl_util_einv_code=>list-unit
                                         code = `` ) ).
    " a code of one list is not one of another
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_einv_code=>exists(
                                         list = zabaputil_cl_util_einv_code=>list-currency
                                         code = `DE` ) ).

  ENDMETHOD.

  METHOD exists_case.

    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_einv_code=>exists(
                                         list = zabaputil_cl_util_einv_code=>list-currency
                                         code = `eur` ) ).
    " the name of the list is not case-sensitive
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_einv_code=>exists( list = `currency`
                                                                           code = `EUR` ) ).

  ENDMETHOD.

  METHOD exists_unknown_list.

    TRY.
        zabaputil_cl_util_einv_code=>exists( list = `NO_SUCH_LIST`
                                             code = `X` ).
        cl_abap_unit_assert=>fail( `an unknown list raises` ).
      CATCH zabaputil_cx_util_einv_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*NO_SUCH_LIST*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
