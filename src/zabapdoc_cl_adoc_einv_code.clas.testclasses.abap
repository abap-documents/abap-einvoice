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

    DATA temp1 TYPE string_table.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 LIKE LINE OF temp1.
    DATA temp4 LIKE LINE OF temp1.
    DATA temp5 LIKE LINE OF temp1.
    DATA temp6 LIKE LINE OF temp1.
    DATA temp7 LIKE LINE OF temp1.
    DATA temp8 LIKE LINE OF temp1.
    DATA temp9 LIKE LINE OF temp1.
    DATA temp10 LIKE LINE OF temp1.
    DATA temp11 LIKE LINE OF temp1.
    DATA temp12 LIKE LINE OF temp1.
    DATA temp13 LIKE LINE OF temp1.
    DATA temp14 LIKE LINE OF temp1.
    DATA temp15 LIKE LINE OF temp1.
    DATA temp16 LIKE LINE OF temp1.
    DATA temp17 LIKE LINE OF temp1.
    DATA temp18 LIKE LINE OF temp1.
    DATA lt_case LIKE temp1.
    DATA lv_case LIKE LINE OF lt_case.
      DATA lv_list TYPE string.
      DATA lv_code TYPE string.
    CLEAR temp1.
    temp2 = |{ zabapdoc_cl_adoc_einv_code=>list-currency } EUR|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |{ zabapdoc_cl_adoc_einv_code=>list-currency } CHF|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |{ zabapdoc_cl_adoc_einv_code=>list-country } DE|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |{ zabapdoc_cl_adoc_einv_code=>list-country } FR|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |{ zabapdoc_cl_adoc_einv_code=>list-unit } C62|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |{ zabapdoc_cl_adoc_einv_code=>list-unit } H87|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |{ zabapdoc_cl_adoc_einv_code=>list-unit } XPP|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |{ zabapdoc_cl_adoc_einv_code=>list-vat_category } S|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |{ zabapdoc_cl_adoc_einv_code=>list-vat_category } AE|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |{ zabapdoc_cl_adoc_einv_code=>list-document_type } 380|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |{ zabapdoc_cl_adoc_einv_code=>list-document_type } 381|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |{ zabapdoc_cl_adoc_einv_code=>list-payment_means } 58|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |{ zabapdoc_cl_adoc_einv_code=>list-payment_means } 59|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |{ zabapdoc_cl_adoc_einv_code=>list-electronic_address_scheme } EM|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |{ zabapdoc_cl_adoc_einv_code=>list-electronic_address_scheme } 0088|.
    INSERT temp16 INTO TABLE temp1.
    temp17 = |{ zabapdoc_cl_adoc_einv_code=>list-allowance_reason } 95|.
    INSERT temp17 INTO TABLE temp1.
    temp18 = |{ zabapdoc_cl_adoc_einv_code=>list-charge_reason } FC|.
    INSERT temp18 INTO TABLE temp1.
    lt_case = temp1.

    LOOP AT lt_case INTO lv_case.
      SPLIT lv_case AT ` ` INTO lv_list lv_code.
      cl_abap_unit_assert=>assert_true( act = zabapdoc_cl_adoc_einv_code=>exists( list = lv_list
                                                                                    code = lv_code )
                                        msg = lv_case ).
    ENDLOOP.

  ENDMETHOD.

  METHOD exists_not_in_list.

    cl_abap_unit_assert=>assert_false( zabapdoc_cl_adoc_einv_code=>exists(
                                         list = zabapdoc_cl_adoc_einv_code=>list-currency
                                         code = `XXY` ) ).
    cl_abap_unit_assert=>assert_false( zabapdoc_cl_adoc_einv_code=>exists(
                                         list = zabapdoc_cl_adoc_einv_code=>list-country
                                         code = `ZZ` ) ).
    cl_abap_unit_assert=>assert_false( zabapdoc_cl_adoc_einv_code=>exists(
                                         list = zabapdoc_cl_adoc_einv_code=>list-vat_category
                                         code = `X` ) ).
    cl_abap_unit_assert=>assert_false( zabapdoc_cl_adoc_einv_code=>exists(
                                         list = zabapdoc_cl_adoc_einv_code=>list-document_type
                                         code = `999` ) ).
    cl_abap_unit_assert=>assert_false( zabapdoc_cl_adoc_einv_code=>exists(
                                         list = zabapdoc_cl_adoc_einv_code=>list-unit
                                         code = `` ) ).
    " a code of one list is not one of another
    cl_abap_unit_assert=>assert_false( zabapdoc_cl_adoc_einv_code=>exists(
                                         list = zabapdoc_cl_adoc_einv_code=>list-currency
                                         code = `DE` ) ).

  ENDMETHOD.

  METHOD exists_case.

    cl_abap_unit_assert=>assert_false( zabapdoc_cl_adoc_einv_code=>exists(
                                         list = zabapdoc_cl_adoc_einv_code=>list-currency
                                         code = `eur` ) ).
    " the name of the list is not case-sensitive
    cl_abap_unit_assert=>assert_true( zabapdoc_cl_adoc_einv_code=>exists( list = `currency`
                                                                           code = `EUR` ) ).

  ENDMETHOD.

  METHOD exists_unknown_list.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_einv_error.

    TRY.
        zabapdoc_cl_adoc_einv_code=>exists( list = `NO_SUCH_LIST`
                                             code = `X` ).
        cl_abap_unit_assert=>fail( `an unknown list raises` ).
      CATCH zabapdoc_cx_adoc_einv_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*NO_SUCH_LIST*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
